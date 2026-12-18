import Foundation

public final class RuntimeManager: Sendable {
  public static let imageName = "aukai:latest"
  public static let composeProjectName = SessionCommandBuilder.composeProjectName

  private let runner: CommandRunning
  private let sessionBuilder: SessionCommandBuilder
  private let explicitRuntimeDirectory: URL?

  public init(
    runner: CommandRunning = ProcessCommandRunner(),
    sessionBuilder: SessionCommandBuilder = SessionCommandBuilder(),
    runtimeDirectory: URL? = nil
  ) {
    self.runner = runner
    self.sessionBuilder = sessionBuilder
    self.explicitRuntimeDirectory = runtimeDirectory
  }

  public func resolveRuntimeDirectory(bundle: Bundle = .main) throws -> URL {
    if let explicitRuntimeDirectory {
      return explicitRuntimeDirectory
    }

    let fm = FileManager.default
    var candidates: [URL] = []

    if let resourceURL = bundle.resourceURL {
      candidates.append(resourceURL.appendingPathComponent("runtime", isDirectory: true))
    }

    let currentDir = URL(fileURLWithPath: fm.currentDirectoryPath, isDirectory: true)
    candidates.append(currentDir)
    candidates.append(currentDir.deletingLastPathComponent())
    candidates.append(currentDir.deletingLastPathComponent().deletingLastPathComponent())

    for candidate in candidates {
      let composeFile = candidate.appendingPathComponent("docker-compose.yml")
      let dockerfile = candidate.appendingPathComponent("Dockerfile")
      if fm.fileExists(atPath: composeFile.path) && fm.fileExists(atPath: dockerfile.path) {
        return candidate
      }
    }

    throw BootstrapError(
      title: "Artefatos do container não encontrados",
      message: "Não foi possível localizar Dockerfile e docker-compose.yml no bundle do Aukai.",
      suggestion: "Reconstrua o aplicativo usando ./scripts/build-macos-app.sh."
    )
  }

  public func detectActiveRuntime() -> RuntimeProvider? {
    let info = runner.run(
      executable: "docker",
      arguments: ["info", "--format", "{{.OperatingSystem}} {{.Name}}"],
      workingDirectory: nil,
      environment: [:]
    )
    guard info.succeeded else {
      return nil
    }

    let compose = runner.run(
      executable: "docker",
      arguments: ["compose", "version"],
      workingDirectory: nil,
      environment: [:]
    )
    guard compose.succeeded else {
      return nil
    }

    let combined = (info.stdout + " " + info.stderr).lowercased()
    if combined.contains("orbstack") {
      return .orbstack
    }
    if combined.contains("colima") || combined.contains("lima") {
      return .colima
    }
    if combined.contains("docker desktop") {
      return .dockerDesktop
    }
    return .genericDocker
  }

  public func prepareSession(
    forceRebuild: Bool = false,
    onPhase: @Sendable (BootstrapPhase) -> Void = { _ in },
    onLog: @Sendable (String) -> Void = { _ in }
  ) throws -> RuntimeSessionPlan {
    let runtimeDir = try resolveRuntimeDirectory()

    onPhase(.checkingRuntime)
    onLog("Verificando runtime compatível com Docker...")
    let provider = try ensureRuntimeReady(onPhase: onPhase, onLog: onLog)
    onLog("Runtime ativo detectado: \(provider.rawValue).")

    try ensureImageBuilt(
      in: runtimeDir,
      forceRebuild: forceRebuild,
      onPhase: onPhase,
      onLog: onLog
    )

    onPhase(.checkingAuth)
    onLog("Verificando sessão do assistente no volume persistente...")
    let authenticated = isAgyAuthenticated(in: runtimeDir)
    if authenticated {
      onLog("Sessão autenticada encontrada. Abrindo assistente...")
    } else {
      onLog("Primeira autenticação necessária: iniciando agy login no terminal dedicado.")
    }

    let plan = sessionBuilder.buildSessionPlan(
      provider: provider,
      runtimeDirectory: runtimeDir,
      requiresLogin: !authenticated
    )
    onPhase(.ready(plan))
    return plan
  }

  public func ensureRuntimeReady(
    onPhase: @Sendable (BootstrapPhase) -> Void = { _ in },
    onLog: @Sendable (String) -> Void = { _ in }
  ) throws -> RuntimeProvider {
    if let active = detectActiveRuntime() {
      return active
    }

    // Prioriza Colima quando ja estiver instalado (100% open-source).
    let hasColima = runner.run(
      executable: "which",
      arguments: ["colima"],
      workingDirectory: nil,
      environment: [:]
    ).succeeded

    if hasColima {
      return try startColimaAndVerify(onPhase: onPhase, onLog: onLog)
    }

    // Se OrbStack ou Docker Desktop ja estiverem instalados, respeita o runtime existente (BR-01).
    let hasOrbctl = runner.run(
      executable: "which",
      arguments: ["orbctl"],
      workingDirectory: nil,
      environment: [:]
    ).succeeded

    if hasOrbctl {
      onLog("OrbStack detectado (parado). Iniciando OrbStack...")
      let startOrb = runner.run(
        executable: "orbctl",
        arguments: ["start"],
        workingDirectory: nil,
        environment: [:]
      )
      guard startOrb.succeeded, let provider = detectActiveRuntime() else {
        throw BootstrapError(
          title: "OrbStack instalado, mas não iniciou",
          message: startOrb.stderr.isEmpty ? "Não foi possível iniciar o OrbStack automaticamente." : startOrb.stderr.trimmingCharacters(in: .whitespacesAndNewlines),
          suggestion: "Abra o app OrbStack manualmente e clique em Tentar Novamente."
        )
      }
      return provider
    }

    let hasDockerDesktop = runner.run(
      executable: "test",
      arguments: ["-d", "/Applications/Docker.app"],
      workingDirectory: nil,
      environment: [:]
    ).succeeded

    if hasDockerDesktop {
      throw BootstrapError(
        title: "Docker Desktop não está em execução",
        message: "O Docker Desktop está instalado, mas o daemon não está ativo.",
        suggestion: "Abra o Docker Desktop e clique em Tentar Novamente."
      )
    }

    let hasBrew = runner.run(
      executable: "which",
      arguments: ["brew"],
      workingDirectory: nil,
      environment: [:]
    ).succeeded

    guard hasBrew else {
      throw BootstrapError(
        title: "Pré-requisito ausente (Docker / Homebrew)",
        message: "Nenhum runtime Docker está ativo e o Homebrew não foi encontrado para instalar o Colima automaticamente.",
        suggestion: "Instale o Homebrew (https://brew.sh) ou um runtime compatível com Docker (Colima, OrbStack ou Docker Desktop) e clique em Tentar Novamente."
      )
    }

    onPhase(.installingColima)
    onLog("Instalando colima, docker e docker-compose via Homebrew...")
    let install = runner.run(
      executable: "brew",
      arguments: ["install", "colima", "docker", "docker-compose"],
      workingDirectory: nil,
      environment: [:]
    )
    guard install.succeeded else {
      throw BootstrapError(
        title: "Falha ao instalar Colima",
        message: install.stderr.isEmpty ? "O Homebrew retornou erro durante a instalação." : install.stderr.trimmingCharacters(in: .whitespacesAndNewlines),
        suggestion: "Verifique sua conexão com a internet e clique em Tentar Novamente."
      )
    }

    return try startColimaAndVerify(onPhase: onPhase, onLog: onLog)
  }

  private func startColimaAndVerify(
    onPhase: @Sendable (BootstrapPhase) -> Void,
    onLog: @Sendable (String) -> Void
  ) throws -> RuntimeProvider {
    onPhase(.startingColima)
    onLog("Iniciando daemon Colima...")
    let start = runner.run(
      executable: "colima",
      arguments: ["start"],
      workingDirectory: nil,
      environment: [:]
    )
    guard start.succeeded else {
      throw BootstrapError(
        title: "Falha ao iniciar o Colima",
        message: start.stderr.isEmpty ? "O daemon Colima não conseguiu iniciar." : start.stderr.trimmingCharacters(in: .whitespacesAndNewlines),
        suggestion: "Verifique se há recursos disponíveis no macOS ou inicie seu runtime Docker e clique em Tentar Novamente."
      )
    }

    guard let provider = detectActiveRuntime() else {
      throw BootstrapError(
        title: "Docker daemon indisponível",
        message: "O Colima foi iniciado, mas o CLI docker/docker compose ainda não responde.",
        suggestion: "Aguarde alguns segundos e clique em Tentar Novamente."
      )
    }
    return provider
  }

  public func ensureImageBuilt(
    in runtimeDirectory: URL,
    forceRebuild: Bool = false,
    onPhase: @Sendable (BootstrapPhase) -> Void = { _ in },
    onLog: @Sendable (String) -> Void = { _ in }
  ) throws {
    if !forceRebuild {
      let inspect = runner.run(
        executable: "docker",
        arguments: ["image", "inspect", Self.imageName],
        workingDirectory: runtimeDirectory,
        environment: [:]
      )
      if inspect.succeeded {
        onLog("Imagem \(Self.imageName) já disponível localmente.")
        return
      }
    }

    onPhase(.buildingImage)
    onLog("Construindo imagem \(Self.imageName)...")
    var buildArgs = [
      "compose",
      "--project-name",
      Self.composeProjectName,
      "build",
    ]
    if forceRebuild {
      buildArgs.append("--no-cache")
    }

    let build = runner.run(
      executable: "docker",
      arguments: buildArgs,
      workingDirectory: runtimeDirectory,
      environment: [:]
    )
    guard build.succeeded else {
      throw BootstrapError(
        title: "Falha no build da imagem",
        message: build.stderr.isEmpty ? "Não foi possível construir \(Self.imageName)." : build.stderr.trimmingCharacters(in: .whitespacesAndNewlines),
        suggestion: "Verifique sua conexão com a internet e clique em Tentar Novamente."
      )
    }
    onLog("Imagem \(Self.imageName) pronta.")
  }

  /// Verifica apenas a existência de arquivos de sessão em `/home/aukai/.gemini`
  /// dentro do volume persistente — nunca lê nem imprime conteúdos de tokens (BR-04).
  public func isAgyAuthenticated(in runtimeDirectory: URL) -> Bool {
    let probe = runner.run(
      executable: "docker",
      arguments: [
        "compose",
        "--project-name",
        Self.composeProjectName,
        "run",
        "--rm",
        "--no-deps",
        "--entrypoint",
        "sh",
        SessionCommandBuilder.serviceName,
        "-c",
        "test -d /home/aukai/.gemini && find /home/aukai/.gemini -maxdepth 3 -type f \\( -name '*auth*' -o -name '*oauth*' -o -name '*token*' -o -name '*cred*' -o -name '*account*' \\) 2>/dev/null | grep -q .",
      ],
      workingDirectory: runtimeDirectory,
      environment: [:]
    )
    return probe.succeeded
  }

  public func cleanupContainer(named containerName: String) {
    _ = runner.run(
      executable: "docker",
      arguments: sessionBuilder.cleanupArguments(for: containerName),
      workingDirectory: nil,
      environment: [:]
    )
  }
}

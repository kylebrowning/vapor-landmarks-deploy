import Fluent
import FluentPostgresDriver
import FluentSQLiteDriver
import NIOSSL
import Vapor

public func configure(_ app: Application) async throws {
    if let databaseURL = Environment.get("DATABASE_URL") {
        var configuration = try SQLPostgresConfiguration(url: databaseURL)

        // RDS requires TLS, and its CA is not in the system trust store
        if let caPath = Environment.get("DATABASE_CA_PATH") {
            var tls = TLSConfiguration.makeClientConfiguration()
            tls.trustRoots = .file(caPath)
            configuration.coreConfiguration.tls = .require(try NIOSSLContext(configuration: tls))
        }
        app.databases.use(.postgres(configuration: configuration), as: .psql)
    } else {
        // Fall back to SQLite for local development
        app.databases.use(.sqlite(.file("db.sqlite")), as: .sqlite)
    }

    // Clear default error middleware and use our custom one
    app.middleware = .init()
    app.middleware.use(CustomErrorMiddleware())

    // Register migrations
    app.migrations.add(CreateLandmark())
    app.migrations.add(SeedLandmarks())

    if app.environment == .development {
        try await app.autoMigrate()
    }

    try routes(app)
}

import Fluent
import FluentPostgresDriver
import FluentSQLiteDriver
import Vapor

public func configure(_ app: Application) async throws {
    if let databaseURL = Environment.get("DATABASE_URL") {
        try app.databases.use(
            .postgres(url: databaseURL),
            as: .psql
        )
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

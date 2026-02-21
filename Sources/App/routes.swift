import Fluent
import Vapor

func routes(_ app: Application) throws {
    app.get { req async in
        "Landmarks API is running."
    }

    app.get("health") { req async throws -> HTTPStatus in
        // Verify database connectivity
        _ = try await LandmarkModel.query(on: req.db).count()
        return .ok
    }

    try app.register(collection: LandmarkController())
}

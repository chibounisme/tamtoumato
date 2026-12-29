import ServiceManagement

protocol LoginService {
    var status: SMAppService.Status { get }
    func register() throws
    func unregister() throws
}

extension SMAppService: LoginService {}

struct LoginItem {
    private let service: any LoginService
    private var status: SMAppService.Status
    private(set) var error: String?
    var enabled: Bool

    init(service: any LoginService = SMAppService.mainApp) {
        self.service = service
        status = service.status
        enabled = Self.requested(status)
    }

    private static func requested(_ status: SMAppService.Status) -> Bool {
        status == .enabled || status == .requiresApproval
    }

    var needsApproval: Bool { enabled && status == .requiresApproval }

    mutating func save() -> Bool {
        guard enabled != Self.requested(status) else { return true }
        let requested = enabled
        var failure: Error?
        do {
            if Self.requested(service.status) != requested {
                if requested {
                    try service.register()
                } else {
                    try service.unregister()
                }
            }
        } catch {
            failure = error
        }
        self = LoginItem(service: service)
        guard enabled == requested else {
            error = failure?.localizedDescription ?? "macOS couldn’t update Start at Login."
            return false
        }
        return true
    }
}

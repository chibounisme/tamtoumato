import ServiceManagement
import Testing
@testable import tamtoumato

private final class TestLoginService: LoginService {
    enum Failure: Error { case denied }

    var status: SMAppService.Status = .notRegistered
    var afterRegistration: SMAppService.Status = .enabled
    var changes: [Bool] = []
    var fail = false

    func register() throws {
        changes.append(true)
        if fail { throw Failure.denied }
        status = afterRegistration
    }

    func unregister() throws {
        changes.append(false)
        if fail { throw Failure.denied }
        status = .notRegistered
    }
}

struct LoginItemTests {
    @Test func onlyChangesOnSave() {
        let service = TestLoginService()
        var item = LoginItem(service: service)
        #expect(!item.enabled)
        item.enabled = true
        #expect(service.changes.isEmpty)
        #expect(!LoginItem(service: service).enabled)
        #expect(item.save() == true)
        #expect(LoginItem(service: service).enabled)
        #expect(item.save() == true)
        item.enabled = false
        #expect(item.save() == true)
        #expect(service.changes == [true, false])
        #expect(!LoginItem(service: service).enabled)
    }

    @Test func scheduleOnlyEditsRespectChangesInSystemSettings() {
        let service = TestLoginService()
        var item = LoginItem(service: service)
        service.status = .enabled
        #expect(item.save() == true)
        #expect(service.changes.isEmpty)
        #expect(LoginItem(service: service).enabled)
    }

    @Test func pendingApprovalCanBeCancelled() {
        let service = TestLoginService()
        service.afterRegistration = .requiresApproval
        var item = LoginItem(service: service)
        item.enabled = true
        #expect(item.save() == true)
        #expect(item.needsApproval)
        #expect(item.error == nil)
        item.enabled = false
        #expect(item.save() == true)
        #expect(!item.needsApproval)
        #expect(service.changes == [true, false])
    }

    @Test(arguments: [true, false])
    func failureRestoresTheSystemSetting(initiallyEnabled: Bool) {
        let service = TestLoginService()
        service.status = initiallyEnabled ? .enabled : .notRegistered
        service.fail = true
        var item = LoginItem(service: service)
        item.enabled.toggle()
        #expect(item.save() == false)
        #expect(item.enabled == initiallyEnabled)
        #expect(item.error != nil)
    }
}

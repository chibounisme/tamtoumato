import Foundation
import JavaScriptCore
import Testing
@testable import tamtoumato

struct BreakSceneTests {
    @Test func rotationSurvivesRestarts() throws {
        let domain = UUID().uuidString
        let defaults = try #require(UserDefaults(suiteName: domain))
        defer { defaults.removePersistentDomain(forName: domain) }
        let cycle = BreakScene.allCases.map { _ in BreakScene.next(in: defaults) }
        #expect(Set(cycle) == Set(BreakScene.allCases))
        #expect(BreakScene.next(in: defaults) == cycle.first)
        defaults.set(500, forKey: "nextBreakScene")
        #expect(BreakScene.next(in: defaults) == .eclipse)
    }

    @Test func previewAndPinnedScenesLeaveRotationAlone() throws {
        let domain = UUID().uuidString
        let defaults = try #require(UserDefaults(suiteName: domain))
        defer { defaults.removePersistentDomain(forName: domain) }
        #expect(BreakScene.selection(in: defaults) == nil)
        let upcoming = BreakScene.upcoming(in: defaults)
        for scene in BreakScene.allCases {
            BreakScene.save(scene, in: defaults)
            #expect(BreakScene.selection(in: defaults) == scene)
            #expect(BreakScene.next(in: defaults) == scene)
            #expect(BreakScene.next(in: defaults) == scene)
        }
        BreakScene.save(nil, in: defaults)
        #expect(BreakScene.selection(in: defaults) == nil)
        #expect(BreakScene.next(in: defaults) == upcoming)
    }

    @Test func geometryUsesTheMenuBarDisplay() {
        let geometry = BreakGeometry(display: CGRect(x: -1440, y: 900, width: 1440, height: 900),
                                     primaryHeight: 900)
        #expect(geometry.origin(CGPoint(x: -720, y: 1782)) == ["x": 240, "y": 6])
        #expect(geometry.origin(CGPoint(x: 300, y: 880)) == geometry.origin(nil))
        let clipped = geometry.edge(CGRect(x: -1530, y: -810, width: 690, height: 480))
        #expect(clipped == ["x": 0, "y": 30, "w": 200])
        #expect(geometry.edge(CGRect(x: 0, y: 120, width: 500, height: 300)) == nil)
        #expect(geometry.edge(CGRect(x: -1440, y: -900, width: 1440, height: 900)) == nil)
    }

    @Test func allWorldsRenderAndDismiss() throws {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent("Resources/Breaks")
        let context = try #require(JSContext())
        for file in ["actions", "transition", "scenery", "renderer"] {
            let url = root.appendingPathComponent(file + ".js")
            context.evaluateScript(try String(contentsOf: url, encoding: .utf8), withSourceURL: url)
            try #require(context.exception == nil)
        }
        let layers = try #require(context.evaluateScript("places.flatMap(p => p.layers)")?.toArray() as? [String])
        #expect(layers.count == BreakScene.allCases.count * 3)
        for layer in layers + ["numbers"] {
            let data = try Data(contentsOf: root.appendingPathComponent("art/\(layer).png"))
            #expect(data.starts(with: [137, 80, 78, 71]))
        }
        let result = context.evaluateScript("""
            function exerciseScenes() {
                const noop = () => {}
                const gradient = () => ({addColorStop: noop})
                let digits = []
                const art = {numbers: {}}
                const canvas = new Proxy({
                    createRadialGradient: gradient, createLinearGradient: gradient,
                    createImageData: (w,h) => ({data:new Uint8Array(w*h*4)}),
                    drawImage(image, x) {if(image === art.numbers) digits.push((x-1)/46)}
                }, {get: (target,key) => target[key] ?? noop})
                if(gestures.length !== places.length) return false
                return places.every((_,scene) => {
                    const options = {scene, origin:{x:360,y:6}, windows:[], time:'999:00', animate:true}
                    const screen = renderer(canvas, art, options, () => ({getContext:()=>canvas}))
                    screen.draw(1,.01)
                    if(screen.down(240,133)) return false
                    screen.draw(10,.5)
                    if(digits.join('') !== '99900') return false
                    digits = []
                    screen.updateTime('04:59')
                    screen.draw(11,.5)
                    if(digits.join('') !== '0459') return false
                    if(screen.down(4,4))return false
                    if(scene===4){
                        screen.down(240,133)
                        screen.draw(12,.2)
                        screen.cancel()
                        screen.draw(14,2)
                        if(screen.finished)return false
                    }
                    for(const [x,y] of gestures[scene].points) {
                        if(!screen.down(x,y)) return false
                        screen.draw(15,.9)
                        screen.up(x,y)
                    }
                    screen.draw(17,2)
                    digits = []
                    return screen.finished
                })
            }
            exerciseScenes()
            """)
        #expect(context.exception == nil)
        #expect(result?.toBool() == true)
    }
}

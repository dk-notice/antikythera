import MetalKit
import Observation
import Scene
import Renderer
import SwiftUI

/// The Metal view that fills the window, drawn by the `FrameRenderer` at the viewer's moment and
/// camera: on every display refresh while something moves by itself (`Viewer.isMoving`), and
/// otherwise once for each change to what the viewer shows, so a still window leaves the GPU idle
/// (light session, 2026-12-13; it once drew 120 times a second regardless). Drag to orbit, shift-
/// or right-drag to pan, scroll or pinch to zoom. Adapted from Lepine.
struct MechanismView: NSViewRepresentable {
    let viewer: Viewer

    func makeCoordinator() -> WindowRenderer { WindowRenderer(viewer: viewer) }

    func makeNSView(context: Context) -> OrbitingMTKView {
        let view = OrbitingMTKView(frame: .zero, device: viewer.renderer.device)
        view.colorPixelFormat = FrameRenderer.colorPixelFormat
        view.depthStencilPixelFormat = .invalid  // the renderer keeps its own depth
        view.preferredFramesPerSecond = 120
        view.delegate = context.coordinator
        view.viewer = viewer
        return view
    }

    func updateNSView(_ view: OrbitingMTKView, context: Context) {}
}

/// An `MTKView` that turns mouse and trackpad input into the viewer's `camera` command, the one
/// the control channel sends too, and the window's date keys into theirs (`DateKeys`).
final class OrbitingMTKView: MTKView {
    var viewer: Viewer?
    private var keyMonitor: Any?
    /// Whether this drag pans rather than orbits: decided when the button goes down, so pressing
    /// or letting go of Shift halfway doesn't switch. From Lepine.
    private var dragPans = false

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        if let keyMonitor { NSEvent.removeMonitor(keyMonitor) }
        keyMonitor = nil
        guard let window else { return }
        // Otherwise macOS puts the typing cursor in the control bar's date field at launch, and the
        // field, being typed in, stops following the moment.
        window.makeFirstResponder(self)
        // A monitor rather than keyDown: the keys work whichever control was clicked last, except
        // a text field being typed into (`DateKeys.handle` lets those through).
        keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { @MainActor [weak self] event in
            guard let self, let viewer = self.viewer, event.window === self.window else { return event }
            return DateKeys.handle(event, viewer: viewer) ? nil : event
        }
    }

    override var acceptsFirstResponder: Bool { true }

    /// A click on the mechanism ends typing in the date field.
    override func mouseDown(with event: NSEvent) {
        window?.makeFirstResponder(self)
        dragPans = event.modifierFlags.contains(.shift)
    }

    override func mouseDragged(with event: NSEvent) {
        if dragPans {
            pan(with: event)
        } else {
            // Dragging right turns the mechanism to the right, as if pushing its near side.
            move { $0.dragged(dx: -Double(event.deltaX), dy: -Double(event.deltaY)) }
        }
    }

    // Handled here, not passed on: NSView's default hands a right press up to the SwiftUI host,
    // which may take the drag or show a menu (found in Lepine).
    override func rightMouseDown(with event: NSEvent) {}
    override func rightMouseUp(with event: NSEvent) {}

    override func rightMouseDragged(with event: NSEvent) {
        pan(with: event)
    }

    /// The mechanism follows the pointer: deltaY counts down the screen, so up is its negative.
    private func pan(with event: NSEvent) {
        let height = Double(bounds.height)
        move { $0.panned(right: Double(event.deltaX), up: -Double(event.deltaY), viewHeight: height) }
    }

    override func scrollWheel(with event: NSEvent) {
        // A trackpad sends many small precise deltas, a mouse wheel a few coarse ones.
        let perPoint = event.hasPreciseScrollingDeltas ? 0.01 : 0.1
        move { $0.zoomed(by: exp(Double(event.scrollingDeltaY) * perPoint)) }
    }

    override func magnify(with event: NSEvent) {
        // exp, not 1 + magnification: always positive, however fast the pinch.
        move { $0.zoomed(by: exp(Double(event.magnification))) }
    }

    private func move(_ change: (OrbitCamera) -> OrbitCamera) {
        guard let viewer else { return }
        _ = try? viewer.perform(.camera(change(viewer.shownCamera)))  // a camera change can't fail
    }
}

/// Hands the viewer's scene to the renderer each frame. Holds no drawing or mechanism logic.
@MainActor
final class WindowRenderer: NSObject, MTKViewDelegate {
    let viewer: Viewer
    /// The render error last logged, so a failure repeated every frame is logged once; the
    /// GPU's apart, as it arrives after the frame that set up its work had already worked.
    private var loggedError: String?
    private var loggedGPUError: String?

    init(viewer: Viewer) {
        self.viewer = viewer
    }

    func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {
        view.needsDisplay = true
    }

    func draw(in view: MTKView) {
        guard let drawable = view.currentDrawable else {
            // No frame drawn means no change is watched below: ask again, or an idle window
            // would keep its old picture through every later change (found in review).
            Task { @MainActor [weak view] in view?.needsDisplay = true }
            return
        }
        let texture = drawable.texture
        viewer.drawableSize = (texture.width, texture.height)
        viewer.advance()
        // Whatever of the viewer this frame reads, a change to it asks for the next frame. The
        // ask comes as the change is made, before it is finished, so the frame is drawn after.
        let (scene, moving) = withObservationTracking {
            (viewer.currentScene(), viewer.isMoving)
        } onChange: { [weak view] in
            Task { @MainActor in view?.needsDisplay = true }
        }
        // Drawn on the display's timer while something moves, else only when asked
        // (`needsDisplay`): MTKView's two modes.
        view.isPaused = !moving
        view.enableSetNeedsDisplay = !moving
        do {
            // The GPU finishes the frame later: a frame it drops (a fault, a GPU reset) is
            // reported then, or the window would just keep its old picture with no word why.
            try viewer.renderer.renderFrame(scene, into: texture, drawable: drawable) { [weak self] error in
                Task { @MainActor in self?.report(error, from: \.loggedGPUError) }
            }
            report(nil, from: \.loggedError)
        } catch {
            report(error, from: \.loggedError)
        }
    }

    /// Logs `error` unless it is the one last logged from the same place; nil (a frame that
    /// worked) clears it, so the next failure is logged again.
    private func report(_ error: (any Error)?, from last: ReferenceWritableKeyPath<WindowRenderer, String?>) {
        guard let error else { self[keyPath: last] = nil; return }
        let text = "\(error)"
        if text != self[keyPath: last] {
            NSLog("Antikythera: \(text) (logged once while it repeats)")
            self[keyPath: last] = text
        }
    }
}

import Combine
import CoreGraphics
import Foundation

@MainActor
final class ReactionTestEngine: ObservableObject {
    enum Phase {
        case ready
        case waiting
        case targetVisible
        case finished
    }

    @Published private(set) var phase: Phase = .ready
    @Published private(set) var targetPosition = CGPoint(x: 0.5, y: 0.5)
    @Published private(set) var progress: Double = 0
    @Published private(set) var showsTooEarly = false
    @Published private(set) var result: ReactionTestResult?

    let durationSeconds: Double

    private var reactionTimesMs: [Double] = []
    private var falseStarts = 0
    private var startDate = Date()
    private var targetShownDate = Date()
    private var nextTargetTask: Task<Void, Never>?
    private var progressTask: Task<Void, Never>?

    nonisolated init(durationSeconds: Double) {
        self.durationSeconds = durationSeconds
    }

    private var elapsedSeconds: Double {
        Date().timeIntervalSince(startDate)
    }

    func handleTouch() {
        switch phase {
        case .ready: start()
        case .waiting: registerFalseStart()
        case .targetVisible: registerReaction()
        case .finished: break
        }
    }

    func reset() {
        stopTasks()
        reactionTimesMs = []
        falseStarts = 0
        progress = 0
        showsTooEarly = false
        result = nil
        phase = .ready
    }

    func stopTasks() {
        nextTargetTask?.cancel()
        progressTask?.cancel()
    }

    private func start() {
        reactionTimesMs = []
        falseStarts = 0
        startDate = Date()
        phase = .waiting
        startProgressUpdates()
        scheduleNextTarget()
    }

    private func scheduleNextTarget() {
        let delaySeconds = Double.random(in: 1.5...4.0)
        nextTargetTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: UInt64(delaySeconds * 1_000_000_000))
            guard !Task.isCancelled else { return }
            self?.showTarget()
        }
    }

    private func showTarget() {
        guard phase == .waiting else { return }
        targetPosition = CGPoint(x: Double.random(in: 0.2...0.8), y: Double.random(in: 0.2...0.8))
        targetShownDate = Date()
        phase = .targetVisible
    }

    private func registerReaction() {
        let reactionMs = Date().timeIntervalSince(targetShownDate) * 1000
        reactionTimesMs.append(reactionMs)
        if elapsedSeconds >= durationSeconds {
            finish()
        } else {
            phase = .waiting
            scheduleNextTarget()
        }
    }

    private func registerFalseStart() {
        falseStarts += 1
        showsTooEarly = true
        Task { [weak self] in
            try? await Task.sleep(nanoseconds: 700_000_000)
            self?.showsTooEarly = false
        }
    }

    private func startProgressUpdates() {
        progressTask = Task { [weak self] in
            while !Task.isCancelled {
                guard let self else { return }
                if self.phase == .finished { return }
                self.progress = min(1, self.elapsedSeconds / self.durationSeconds)
                if self.elapsedSeconds >= self.durationSeconds && self.phase == .waiting {
                    self.finish()
                    return
                }
                try? await Task.sleep(nanoseconds: 100_000_000)
            }
        }
    }

    private func finish() {
        guard phase != .finished else { return }
        nextTargetTask?.cancel()
        progress = 1
        phase = .finished
        result = ReactionTestResult(reactionTimesMs: reactionTimesMs, falseStarts: falseStarts)
    }
}

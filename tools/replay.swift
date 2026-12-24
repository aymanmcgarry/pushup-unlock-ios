// Plays the drawn push-ups in tools/bodies through Apple's real body finder and the app's own counter.
// Runs on a Mac: see .github/workflows/counter.yml
import Foundation
import Vision
import ImageIO

@main
struct Replay {
    static func main() throws {
        let folder = URL(fileURLWithPath: "tools/bodies"), frames = 9, repetitions = 10
        var failures = 0, saved: [String: [Pose]] = [:]
        for person in ["m", "f"] {
            for view in ["front", "turned", "far", "side"] {
                var poses: [Pose] = []
                for frame in 0..<frames {
                    let file = folder.appendingPathComponent("\(person)-\(view)-\(frame).jpg")
                    guard let source = CGImageSourceCreateWithURL(file as CFURL, nil), let picture = CGImageSourceCreateImageAtIndex(source, 0, nil) else { fatalError("missing \(file.path)") }
                    let request = VNDetectHumanBodyPoseRequest()
                    try VNImageRequestHandler(cgImage: picture).perform([request])
                    let pose = PoseFinder.pose(in: request.results ?? [], shape: Double(picture.width) / Double(picture.height), time: 0)
                    poses.append(pose)
                    var reader = MoveReader(.pushUps)
                    if let first = poses.first { _ = reader.read(first) }
                    let bends = [pose.angle(.leftShoulder, .leftElbow, .leftWrist), pose.angle(.rightShoulder, .rightElbow, .rightWrist)].map { $0.map { "\(Int($0))" } ?? "-" }
                    let height = pose.center(.leftShoulder, .rightShoulder).flatMap { s in pose.center(.leftWrist, .rightWrist).map { s.y - $0.y } }
                    print(person, view, frame, "elbows", bends.joined(separator: "/"), "height", height.map { String(format: "%.3f", $0) } ?? "-", "reads", reader.read(pose))
                }
                saved["\(person)-\(view)"] = poses
                var counter = SetCounter(move: .pushUps, goal: 100), time = 0.0
                func see(_ index: Int) { var pose = poses[index]; pose.time = time; counter.see(pose); time += 1 / 15 }
                for _ in 0..<8 { see(0) }
                for _ in 0..<repetitions { for index in Array(0..<frames) + Array((1..<frames - 1).reversed()) { see(index) } }
                for _ in 0..<8 { see(0) }
                if counter.count != repetitions { failures += 1 }
                print("RESULT", person, view, "counted \(counter.count) of \(repetitions)")
            }
        }
        let writer = JSONEncoder()
        writer.outputFormatting = .sortedKeys
        try writer.encode(saved).write(to: URL(fileURLWithPath: "seen-poses.json"))
        print(failures == 0 ? "ALL RIGHT" : "\(failures) VIEWS MISCOUNTED")
        exit(failures == 0 ? 0 : 1)
    }
}

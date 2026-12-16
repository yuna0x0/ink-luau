import AVFoundation
import CoreGraphics
import ScreenCaptureKit

// record WINDOW SECONDS OUTPUT: records one window at its full density.
_ = CGMainDisplayID()
let arguments = CommandLine.arguments
let number = CGWindowID(arguments[1])!
let seconds = Double(arguments[2])!
let url = URL(fileURLWithPath: arguments[3])

final class Recorder: NSObject, SCStreamOutput, SCStreamDelegate {
	let writer: AVAssetWriter
	let input: AVAssetWriterInput
	let audio: AVAssetWriterInput
	var started = false
	var frames = 0
	init(width: Int, height: Int) throws {
		try? FileManager.default.removeItem(at: url)
		writer = try AVAssetWriter(outputURL: url, fileType: .mov)
		input = AVAssetWriterInput(mediaType: .video, outputSettings: [
			AVVideoCodecKey: AVVideoCodecType.hevc, AVVideoWidthKey: width, AVVideoHeightKey: height,
			AVVideoCompressionPropertiesKey: [AVVideoAverageBitRateKey: 80_000_000],
		])
		input.expectsMediaDataInRealTime = true
		writer.add(input)
		audio = AVAssetWriterInput(mediaType: .audio, outputSettings: [
			AVFormatIDKey: kAudioFormatLinearPCM, AVSampleRateKey: 48000, AVNumberOfChannelsKey: 2,
			AVLinearPCMBitDepthKey: 16, AVLinearPCMIsFloatKey: false, AVLinearPCMIsBigEndianKey: false, AVLinearPCMIsNonInterleaved: false,
		])
		audio.expectsMediaDataInRealTime = true
		writer.add(audio)
		writer.startWriting()
	}
	func stream(_ stream: SCStream, didOutputSampleBuffer buffer: CMSampleBuffer, of type: SCStreamOutputType) {
		if type == .audio {
			if started, buffer.isValid, audio.isReadyForMoreMediaData { audio.append(buffer) }
			return
		}
		guard type == .screen, buffer.isValid,
			let info = (CMSampleBufferGetSampleAttachmentsArray(buffer, createIfNecessary: false) as? [[SCStreamFrameInfo: Any]])?.first,
			let raw = info[.status] as? Int, SCFrameStatus(rawValue: raw) == .complete else { return }
		if !started { writer.startSession(atSourceTime: buffer.presentationTimeStamp); started = true }
		if input.isReadyForMoreMediaData { input.append(buffer); frames += 1 }
	}
	func stream(_ stream: SCStream, didStopWithError error: Error) { print("stopped:", error.localizedDescription) }
}

let content = try await SCShareableContent.excludingDesktopWindows(false, onScreenWindowsOnly: false)
guard let window = content.windows.first(where: { $0.windowID == number }) else { print("no window"); exit(1) }
let filter = SCContentFilter(desktopIndependentWindow: window)
let configuration = SCStreamConfiguration()
let scale = CGFloat(filter.pointPixelScale)
configuration.width = Int(filter.contentRect.width * scale)
configuration.height = Int(filter.contentRect.height * scale)
configuration.minimumFrameInterval = CMTime(value: 1, timescale: 60)
configuration.showsCursor = false
configuration.ignoreShadowsSingleWindow = true
configuration.queueDepth = 8
configuration.capturesAudio = true
configuration.sampleRate = 48000
configuration.channelCount = 2
let recorder = try Recorder(width: configuration.width, height: configuration.height)
let stream = SCStream(filter: filter, configuration: configuration, delegate: recorder)
try stream.addStreamOutput(recorder, type: .screen, sampleHandlerQueue: DispatchQueue(label: "frames"))
try stream.addStreamOutput(recorder, type: .audio, sampleHandlerQueue: DispatchQueue(label: "sound"))
try await stream.startCapture()
try await Task.sleep(for: .seconds(seconds))
try await stream.stopCapture()
recorder.input.markAsFinished()
recorder.audio.markAsFinished()
await recorder.writer.finishWriting()
print("\(configuration.width)x\(configuration.height), \(recorder.frames) frames")

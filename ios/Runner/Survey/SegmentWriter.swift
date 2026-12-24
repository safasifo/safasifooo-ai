import AVFoundation

/// One independently playable clip. Fragments are written every second, so an
/// unfinished file can still be opened up to its last fragment.
final class SegmentWriter {
  let id: String
  let ordinal: Int
  let continuity: Int
  let relativePath: String
  let first: CMTime
  let firstHostUs: Int64
  let startUtcUs: Int64
  let width: Int
  let height: Int
  private(set) var last: CMTime
  private let writer: AVAssetWriter
  private let input: AVAssetWriterInput

  init(
    trip: String, ordinal: Int, continuity: Int, sample: CMSampleBuffer, pixels: CVPixelBuffer,
    pts: CMTime, hostUs: Int64
  ) throws {
    id = "\(trip)-s\(ordinal)"
    self.ordinal = ordinal
    self.continuity = continuity
    relativePath = "trips/\(trip)/clip-\(ordinal).mov"
    first = pts
    last = pts
    firstHostUs = hostUs
    // UTC of the first frame, not of the moment this code runs.
    startUtcUs = SurveyClock.utcUs - (SurveyClock.hostUs - hostUs)
    let w = CVPixelBufferGetWidth(pixels), h = CVPixelBufferGetHeight(pixels)
    width = w
    height = h
    let url = try SurveyFiles.url(relativePath)
    try? FileManager.default.removeItem(at: url)
    writer = try AVAssetWriter(outputURL: url, fileType: .mov)
    writer.movieFragmentInterval = CMTime(value: 1, timescale: 1)
    let rate = w * h >= 1920 * 1080 ? 9_000_000 : 5_000_000
    func settings(_ codec: AVVideoCodecType) -> [String: Any] {
      [
        AVVideoCodecKey: codec, AVVideoWidthKey: w, AVVideoHeightKey: h,
        AVVideoCompressionPropertiesKey: [
          AVVideoAverageBitRateKey: rate,
          // A key frame each second keeps scrubbing quick.
          AVVideoMaxKeyFrameIntervalDurationKey: 1,
        ],
      ]
    }
    var chosen = settings(.hevc)
    if !writer.canApply(outputSettings: chosen, forMediaType: .video) { chosen = settings(.h264) }
    input = AVAssetWriterInput(
      mediaType: .video, outputSettings: chosen,
      sourceFormatHint: CMSampleBufferGetFormatDescription(sample))
    input.expectsMediaDataInRealTime = true
    guard writer.canAdd(input) else {
      throw SurveyError.make("writer_failure", "The video file could not be created.")
    }
    writer.add(input)
    guard writer.startWriting() else {
      throw writer.error ?? SurveyError.make("writer_failure", "The video file could not be started.")
    }
    writer.startSession(atSourceTime: pts)
  }

  var failed: Bool { writer.status == .failed }
  func localUs(_ t: CMTime) -> Int64 { SurveyClock.us(CMTimeSubtract(t, first)) }

  /// False when the frame was dropped because the encoder is behind.
  func append(_ sample: CMSampleBuffer, pts: CMTime) -> Bool {
    guard writer.status == .writing, input.isReadyForMoreMediaData, input.append(sample) else {
      return false
    }
    last = pts
    return true
  }

  /// Ends exactly where the next clip starts, or one frame after the last.
  func finish(at end: CMTime?) async -> Int64 {
    let stop = end ?? CMTimeAdd(last, CMTime(value: 1, timescale: 30))
    guard writer.status == .writing else { return localUs(stop) }
    input.markAsFinished()
    writer.endSession(atSourceTime: stop)
    await writer.finishWriting()
    return localUs(stop)
  }
}

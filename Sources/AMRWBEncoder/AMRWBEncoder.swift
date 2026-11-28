//
//  AMRWBEncoder.swift
//  Swift wrapper around the VisualOn AMR-WB encoder (vo-amrwbenc).
//
//  The C library is the same encoder Android uses for AMR-WB recording.
//  See Licenses/ for the Apache-2.0 license and NOTICE files.
//

import CAMRWB
import Foundation

/// The nine standardized AMR-WB bitrates (one 20 ms frame per mode).
public enum AMRWBMode: Int32, CaseIterable, Identifiable {
    case bitrate6600  = 0
    case bitrate8850  = 1
    case bitrate12650 = 2
    case bitrate14250 = 3
    case bitrate15850 = 4
    case bitrate18250 = 5
    case bitrate19850 = 6
    case bitrate23050 = 7
    case bitrate23850 = 8

    public var id: Int32 { rawValue }

    public var bitrate: Int {
        switch self {
        case .bitrate6600:  return 6600
        case .bitrate8850:  return 8850
        case .bitrate12650: return 12650
        case .bitrate14250: return 14250
        case .bitrate15850: return 15850
        case .bitrate18250: return 18250
        case .bitrate19850: return 19850
        case .bitrate23050: return 23050
        case .bitrate23850: return 23850
        }
    }

    public var label: String { "\(bitrate) bps" }
}

/// Encodes 16 kHz mono PCM into AMR-WB frames.
///
/// AMR-WB is a fixed 16 kHz, mono codec. Feed the encoder exactly
/// `frameSize` (320 = 20 ms) Int16 samples per call; each call returns one
/// raw AMR-WB frame (TOC byte + payload) ready to append to an `.awb` file
/// after the `#!AMR-WB\n` magic header.
public final class AMRWBEncoder {

    /// Samples per frame: 20 ms at 16 kHz.
    public static let frameSize = 320

    private var state: UnsafeMutableRawPointer?

    public init?() {
        state = E_IF_init()
        if state == nil { return nil }
    }

    deinit {
        if let s = state { E_IF_exit(s) }
    }

    /// Encodes one 20 ms frame of 16 kHz mono Int16 PCM.
    /// - Parameters:
    ///   - frame: exactly `AMRWBEncoder.frameSize` (320) samples.
    ///   - mode:  bitrate mode (`.bitrate23850` is the highest quality).
    ///   - dtx:   enable discontinuous transmission (silence suppression).
    /// - Returns: The encoded frame (TOC byte + payload), or nil on failure.
    public func encode(frame: [Int16], mode: AMRWBMode, dtx: Bool = false) -> Data? {
        guard frame.count == Self.frameSize, let state else { return nil }
        var out = [UInt8](repeating: 0, count: 512)
        let written: Int32 = out.withUnsafeMutableBufferPointer { outBuf in
            frame.withUnsafeBufferPointer { inBuf in
                E_IF_encode(state, mode.rawValue, inBuf.baseAddress, outBuf.baseAddress, dtx ? 1 : 0)
            }
        }
        guard written > 0, written <= Int32(out.count) else { return nil }
        return Data(out[0 ..< Int(written)])
    }
}

// swift-tools-version:5.9
import PackageDescription

// AMRWBEncoder — wraps the VisualOn AMR-WB encoder (vo-amrwbenc, Apache-2.0)
// as a C target (CAMRWB) plus a small Swift API (AMRWBEncoder).
let package = Package(
    name: "AMRWBEncoder",
    platforms: [
        .iOS(.v15),
        .macOS(.v12)
    ],
    products: [
        .library(name: "AMRWBEncoder", targets: ["AMRWBEncoder"])
    ],
    targets: [
        .target(
            name: "CAMRWB",
            cSettings: [
                // vo-amrwbenc expects: -I amrwbenc/inc -I common/include
                // (the public header enc_if.h lives in include/, which SwiftPM
                //  adds to the search path automatically)
                .headerSearchPath("amrwbenc/inc"),
                .headerSearchPath("common/include")
            ]
        ),
        .target(
            name: "AMRWBEncoder",
            dependencies: ["CAMRWB"]
        )
    ]
)

// raw/ のスクリーンショットに見出しを付けて、App Store 用の画像（1284×2778）を ja/ に書き出す。
// 使い方: swift AppStore/make_screenshots.swift（リポジトリの直下で）
import AppKit

struct Shot {
    let name: String
    let title: String
    let highlight: String
    let caption: String
}

let shots = [
    Shot(name: "01-display", title: "画面を、\n点けたまま。", highlight: "点けたまま。", caption: "「開始」を押すだけ。小さな時計が画面に残ります。"),
    Shot(name: "02-settings", title: "小窓の形は、\n5種類。", highlight: "5種類。", caption: "いちばん細いバーなら、ほとんどじゃまになりません。"),
    Shot(name: "03-large", title: "大きくすれば、\n遠くからでも。", highlight: "遠くからでも。", caption: "作業を始めてからの時間が、ひと目で分かります。")
]
let size = CGSize(width: 1284, height: 2778)
let green = NSColor(srgbRed: 0.21, green: 0.78, blue: 0.40, alpha: 1)
let folder = URL(fileURLWithPath: "AppStore/screenshots")

for shot in shots {
    let raw = folder.appendingPathComponent("raw/\(shot.name).png")
    guard
        let screen = NSImage(contentsOf: raw)?.cgImage(forProposedRect: nil, context: nil, hints: nil),
        // App Store は透過のある画像を受け付けない
        let context = CGContext(
            data: nil, width: Int(size.width), height: Int(size.height), bitsPerComponent: 8,
            bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
            bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)
    else { fatalError("読めませんでした: \(raw.path)") }
    NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: false)
    NSColor(white: 0.04, alpha: 1).setFill()
    CGRect(origin: .zero, size: size).fill()

    let paragraph = NSMutableParagraphStyle()
    paragraph.lineHeightMultiple = 1.05
    let title = NSMutableAttributedString(
        string: shot.title,
        attributes: [
            .font: NSFont.systemFont(ofSize: 132, weight: .heavy), .foregroundColor: NSColor.white,
            .paragraphStyle: paragraph
        ])
    title.addAttribute(
        .foregroundColor, value: green, range: (shot.title as NSString).range(of: shot.highlight))
    title.draw(in: CGRect(x: 96, y: size.height - 480, width: size.width - 150, height: 360))
    NSAttributedString(
        string: shot.caption,
        attributes: [
            .font: NSFont.systemFont(ofSize: 44, weight: .medium),
            .foregroundColor: NSColor(white: 0.72, alpha: 1)
        ]
    ).draw(in: CGRect(x: 100, y: size.height - 570, width: size.width - 150, height: 64))

    // 画面は下端まで全部見せる
    let height: CGFloat = 2040
    let width = height * CGFloat(screen.width) / CGFloat(screen.height)
    let frame = CGRect(x: (size.width - width) / 2, y: 90, width: width, height: height)
    NSColor(white: 0.24, alpha: 1).setFill()
    NSBezierPath(roundedRect: frame.insetBy(dx: -18, dy: -18), xRadius: 138, yRadius: 138).fill()
    NSBezierPath(roundedRect: frame, xRadius: 120, yRadius: 120).addClip()
    context.interpolationQuality = .high
    context.draw(screen, in: frame)

    let png = NSBitmapImageRep(cgImage: context.makeImage()!).representation(using: .png, properties: [:])!
    try! png.write(to: folder.appendingPathComponent("ja/\(shot.name).png"))
}

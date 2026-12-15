import AppKit

let folder = URL(fileURLWithPath: CommandLine.arguments[1])
for size in [16, 32, 128, 256, 512] {
    for scale in 1...2 {
        let n = size * scale
        let bmp = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: n, pixelsHigh: n,
            bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
            colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bmp)
        let ctx = NSGraphicsContext.current!.cgContext
        ctx.scaleBy(x: CGFloat(n)/1024, y: CGFloat(n)/1024)
        let tile = NSBezierPath(roundedRect: NSRect(x: 92, y: 92, width: 840, height: 840),
                                xRadius: 195, yRadius: 195)
        ctx.saveGState()
        ctx.setShadow(offset: CGSize(width:0, height:-10), blur: 22, color: NSColor.black.withAlphaComponent(0.23).cgColor)
        NSColor.systemTeal.setFill()
        tile.fill()
        ctx.restoreGState()
        NSGradient(starting: NSColor(srgbRed:0.13,green:0.78,blue:0.62,alpha:1),
                   ending: NSColor(srgbRed:0.02,green:0.30,blue:0.28,alpha:1))!.draw(in:tile,angle:-63)
        let bubble = NSBezierPath()
        bubble.move(to: CGPoint(x:245,y:245))
        bubble.curve(to: CGPoint(x:364,y:665), controlPoint1: CGPoint(x:274,y:366), controlPoint2: CGPoint(x:161,y:530))
        bubble.curve(to: CGPoint(x:764,y:777), controlPoint1: CGPoint(x:478,y:744), controlPoint2: CGPoint(x:623,y:695))
        bubble.curve(to: CGPoint(x:438,y:306), controlPoint1: CGPoint(x:802,y:477), controlPoint2: CGPoint(x:645,y:287))
        bubble.line(to: CGPoint(x:245,y:245))
        bubble.close()
        NSColor.white.setFill()
        bubble.fill()
        let vein = NSBezierPath()
        vein.move(to: CGPoint(x:245,y:245))
        vein.curve(to: CGPoint(x:641,y:628), controlPoint1: CGPoint(x:289,y:440), controlPoint2: CGPoint(x:536,y:471))
        vein.curve(to: CGPoint(x:350,y:263), controlPoint1: CGPoint(x:604,y:466), controlPoint2: CGPoint(x:403,y:424))
        NSColor(srgbRed:0.05,green:0.46,blue:0.385,alpha:1).setFill()
        vein.fill()
        let glint = NSBezierPath()
        ctx.translateBy(x:737,y:327)
        for _ in 0..<4 {
            glint.move(to: CGPoint(x:0,y:106))
            glint.curve(to: CGPoint(x:106,y:0), controlPoint1: CGPoint(x:14,y:28), controlPoint2: CGPoint(x:28,y:14))
            glint.line(to:.zero)
            glint.close()
            ctx.rotate(by:.pi/2)
        }
        NSColor(srgbRed:0.77,green:1,blue:0.59,alpha:1).setFill()
        glint.fill()
        NSGraphicsContext.restoreGraphicsState()
        let filename = "icon_\(size)x\(size)" + (scale == 2 ? "@2x" : "") + ".png"
        try bmp.representation(using:.png, properties:[:])!.write(to:folder.appendingPathComponent(filename))
    }
}

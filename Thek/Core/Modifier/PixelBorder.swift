//
//  PixelBorder.swift
//  Thek
//
//  Created by Riolu on 6/4/26.
//

import SwiftUI

struct PixelRectangle: InsettableShape {
    var pixel: CGFloat = 4
    var insetAmount: CGFloat = 0

    func path(in rect: CGRect) -> Path {
        let r = rect.insetBy(dx: insetAmount, dy: insetAmount)
        var p = Path()
        let x = r.minX
        let y = r.minY
        let w = r.width
        let h = r.height
        let s = pixel

        
        p.move(to: CGPoint(x: x + s, y: y)) //4, 0
        p.addLine(to: CGPoint(x: x + w - s, y: y)) //196, 0
        p.addLine(to: CGPoint(x: x + w - s, y: y + s)) //196, 4
        p.addLine(to: CGPoint(x: x + w, y: y + s)) //200, 4
        p.addLine(to: CGPoint(x: x + w, y: y + h - s)) //200, 96
        p.addLine(to: CGPoint(x: x + w - s, y: y + h - s)) //196, 96
        p.addLine(to: CGPoint(x: x + w - s, y: y + h)) //196, 100
        p.addLine(to: CGPoint(x: x + s, y: y + h)) //4, 100
        p.addLine(to: CGPoint(x: x + s, y: y + h - s)) //4, 96
        p.addLine(to: CGPoint(x: x, y: y + h - s)) //0, 96
        p.addLine(to: CGPoint(x: x, y: y + s)) //0, 4
        p.addLine(to: CGPoint(x: x + s, y: y + s)) //4, 4
        p.closeSubpath()
        return p
    }

    func inset(by amount: CGFloat) -> some InsettableShape {
        var shape = self
        shape.insetAmount += amount
        return shape
    }
}

struct PixelBorder: ViewModifier {
    var backgroundColor: Color = .white
    var borderColor: Color = .black
    var outerBorderColor: Color = .black
    var pixel: CGFloat = 4

    func body(content: Content) -> some View {
        content
            .background(
                PixelRectangle(pixel: pixel)
                    .fill(backgroundColor)
            )
            .overlay(
                PixelRectangle(pixel: pixel)
                    .inset(by: pixel)
                    .stroke(borderColor, lineWidth: pixel)
            )
            .overlay(
                PixelRectangle(pixel: pixel)
                    .stroke(outerBorderColor, lineWidth: pixel)
            )
    }
}

//MARK: pixcelBorder 모디파이어 작업
extension View {
    func pixelBorder(
        backgroundColor: Color = .white,
        borderColor: Color = .black,
        outerBorderColor: Color = .black,
        pixel: CGFloat = 4
    ) -> some View {
        modifier(PixelBorder(
            backgroundColor: backgroundColor,
            borderColor: borderColor,
            outerBorderColor: outerBorderColor,
            pixel: pixel
        ))
    }
}


#Preview {
    Text("방만들기")
        .font(.custom("DungGeunMo", size: 24))
        .padding(.vertical, 20)
        .frame(maxWidth: 300)
        .pixelBorder(backgroundColor: .secondary300, borderColor: .white, outerBorderColor: .yellow)
}

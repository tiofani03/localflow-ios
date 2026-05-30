import SwiftUI

#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

/// A SwiftUI View that renders HTML strings properly using native UILabel / NSTextField
public struct LocalflowHtmlText: View {
    @ObservedObject private var state = LocalflowState.shared
    
    let key: String
    let namedArgs: [String: Any]
    
    public init(_ key: String, namedArgs: [String: Any] = [:]) {
        self.key = key
        self.namedArgs = namedArgs
        state.setupObservers()
    }
    
    public var body: some View {
        let rawHtml = state.string(key, namedArgs: namedArgs)
        if #available(iOS 15.0, macOS 12.0, *) {
            let markdown = rawHtml
                .replacingOccurrences(of: "<b>", with: "**")
                .replacingOccurrences(of: "</b>", with: "**")
                .replacingOccurrences(of: "<i>", with: "*")
                .replacingOccurrences(of: "</i>", with: "*")
            
            if let attr = try? AttributedString(markdown: markdown, options: AttributedString.MarkdownParsingOptions(interpretedSyntax: .inlineOnlyPreservingWhitespace)) {
                Text(attr)
            } else {
                Text(rawHtml)
            }
        } else {
            HTMLText(html: rawHtml)
        }
    }
}

#if canImport(UIKit)
struct HTMLText: UIViewRepresentable {
    let html: String
    
    func makeUIView(context: Context) -> UILabel {
        let label = UILabel()
        label.numberOfLines = 0
        label.lineBreakMode = .byWordWrapping
        return label
    }
    
    func updateUIView(_ uiView: UILabel, context: Context) {
        let data = html.data(using: .utf8) ?? Data()
        if let attributedString = try? NSAttributedString(
            data: data,
            options: [.documentType: NSAttributedString.DocumentType.html,
                      .characterEncoding: String.Encoding.utf8.rawValue],
            documentAttributes: nil
        ) {
            let mutableAttr = NSMutableAttributedString(attributedString: attributedString)
            let fullRange = NSRange(location: 0, length: mutableAttr.length)
            
            // Keep original HTML traits but bump font size slightly to match standard body text
            mutableAttr.enumerateAttribute(.font, in: fullRange, options: .longestEffectiveRangeNotRequired) { value, range, _ in
                if let font = value as? UIFont {
                    let traits = font.fontDescriptor.symbolicTraits
                    let newFont = UIFont.systemFont(ofSize: 17) // Default iOS body size
                    if let descriptor = newFont.fontDescriptor.withSymbolicTraits(traits) {
                        mutableAttr.addAttribute(.font, value: UIFont(descriptor: descriptor, size: 17), range: range)
                    } else {
                        mutableAttr.addAttribute(.font, value: newFont, range: range)
                    }
                }
            }
            
            uiView.attributedText = mutableAttr
        } else {
            uiView.text = html
        }
    }
}
#elseif canImport(AppKit)
struct HTMLText: NSViewRepresentable {
    let html: String
    
    func makeNSView(context: Context) -> NSTextField {
        let textField = NSTextField(wrappingLabelWithString: "")
        textField.isEditable = false
        textField.isSelectable = false
        textField.drawsBackground = false
        return textField
    }
    
    func updateNSView(_ nsView: NSTextField, context: Context) {
        let data = html.data(using: .utf8) ?? Data()
        if let attributedString = try? NSAttributedString(
            data: data,
            options: [.documentType: NSAttributedString.DocumentType.html,
                      .characterEncoding: String.Encoding.utf8.rawValue],
            documentAttributes: nil
        ) {
            nsView.attributedStringValue = attributedString
        } else {
            nsView.stringValue = html
        }
    }
}
#endif

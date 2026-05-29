//
//  CodeEdit.swift
//  SwiftChallenge
//
//  Created by Charles de Pluvié on 19/04/2023.
//

import SwiftUI
import Highlightr

struct HighlightrTextView: UIViewRepresentable {
    
    @Binding var text: String
    
    let highlightr = Highlightr()
    
    init(text: Binding<String>) {
        self._text = text
        highlightr?.setTheme(to: "ocean")
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    func makeUIView(context: Context) -> UITextView {
        let textView = UITextView()
        textView.delegate = context.coordinator
        textView.autocorrectionType = .no
        textView.autocapitalizationType = .none
        textView.isScrollEnabled = true
        textView.font = highlightr?.theme.codeFont
        textView.backgroundColor = UIColor(Color.codeBg)
        return textView
    }
    
    func updateUIView(_ uiView: UITextView, context: Context) {
        uiView.attributedText = highlightr?.highlight(text, as: "swift")
    }
    
    class Coordinator: NSObject, UITextViewDelegate {
        var parent: HighlightrTextView
        
        init(_ parent: HighlightrTextView) {
            self.parent = parent
        }
        
        func textViewDidChange(_ textView: UITextView) {
            self.parent.text = textView.text
        }
    }
}


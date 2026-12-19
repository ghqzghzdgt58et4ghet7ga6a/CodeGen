import SwiftUI
import UIKit

struct ContentView: View {
    private let codeLength = 15

    @State private var code: String = ""
    @State private var useUpper = true
    @State private var useLower = true
    @State private var useDigits = true
    @State private var useSymbols = false
    @State private var history: [String] = []
    @State private var copied = false

    private var alphabet: [Character] {
        var chars = ""
        if useUpper   { chars += "ABCDEFGHIJKLMNOPQRSTUVWXYZ" }
        if useLower   { chars += "abcdefghijklmnopqrstuvwxyz" }
        if useDigits  { chars += "0123456789" }
        if useSymbols { chars += "!@#$%^&*()-_=+?" }
        return Array(chars)
    }

    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Text(code.isEmpty ? "—" : code)
                    .font(.system(size: 26, weight: .semibold, design: .monospaced))
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(12)

                HStack(spacing: 12) {
                    Button(action: generate) {
                        Label("Générer", systemImage: "arrow.clockwise")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)

                    Button(action: copy) {
                        Label(copied ? "Copié" : "Copier",
                              systemImage: copied ? "checkmark" : "doc.on.doc")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .disabled(code.isEmpty)
                }

                Form {
                    Section(header: Text("Caractères (\(codeLength))")) {
                        Toggle("Majuscules", isOn: $useUpper)
                        Toggle("Minuscules", isOn: $useLower)
                        Toggle("Chiffres", isOn: $useDigits)
                        Toggle("Symboles", isOn: $useSymbols)
                    }
                    if !history.isEmpty {
                        Section(header: Text("Historique")) {
                            ForEach(history, id: \.self) { item in
                                Text(item)
                                    .font(.system(.body, design: .monospaced))
                                    .onTapGesture { UIPasteboard.general.string = item }
                            }
                        }
                    }
                }
            }
            .padding(.top)
            .padding(.horizontal)
            .navigationTitle("Générateur de codes")
            .onAppear { if code.isEmpty { generate() } }
        }
        .navigationViewStyle(.stack)
    }

    private func generate() {
        let chars = alphabet
        guard !chars.isEmpty else { code = ""; return }
        var rng = SystemRandomNumberGenerator() // cryptographiquement sûr
        code = String((0..<codeLength).map { _ in chars.randomElement(using: &rng)! })
        copied = false
        history.insert(code, at: 0)
        if history.count > 10 { history.removeLast() }
    }

    private func copy() {
        UIPasteboard.general.string = code
        copied = true
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View { ContentView() }
}

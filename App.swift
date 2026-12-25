import SwiftUI
import UIKit

@main struct GlassLabApp: App {
    var body: some Scene { WindowGroup { ContentView() } }
}

enum Item: String, CaseIterable, Identifiable {
    case slider = "Slider", toggle = "Toggle", button = "Button", card = "Card", picker = "Picker", morph = "Morph"
    var id: Self { self }
}

struct ContentView: View {
    @State private var item = Item.slider
    @State private var clear = false
    @State private var interactive = true
    @State private var tinted = false
    @State private var tint = Color.blue
    @State private var radius = 24.0
    @State private var padding = 20.0
    @State private var backdrop = 0
    @State private var value = 0.5
    @State private var on = true
    @State private var choice = 1
    @State private var expanded = false
    @Namespace private var space

    var glass: Glass {
        var g: Glass = clear ? .clear : .regular
        if tinted { g = g.tint(tint.opacity(0.6)) }
        return g.interactive(interactive)
    }
    var shape: RoundedRectangle { RoundedRectangle(cornerRadius: radius) }

    var code: String {
        var s = ".glassEffect(.\(clear ? "clear" : "regular")"
        if tinted {
            var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
            UIColor(tint).getRed(&r, green: &g, blue: &b, alpha: &a)
            s += String(format: ".tint(Color(red: %.2f, green: %.2f, blue: %.2f).opacity(0.6))", r, g, b)
        }
        return s + ".interactive(\(interactive)), in: .rect(cornerRadius: \(Int(radius))))"
    }

    var body: some View {
        VStack(spacing: 0) {
            preview
                .frame(maxWidth: .infinity)
                .frame(height: 300)
                .background { background.ignoresSafeArea(edges: .top) }
                .clipped()
            Form {
                Picker("Component", selection: $item) {
                    ForEach(Item.allCases) { Text($0.rawValue).tag($0) }
                }
                Picker("Background", selection: $backdrop) {
                    Text("Colors").tag(0); Text("Stripes").tag(1); Text("Dark").tag(2)
                }
                Section("Glass") {
                    Toggle("Clear style", isOn: $clear)
                    Toggle("Interactive", isOn: $interactive)
                    Toggle("Tint", isOn: $tinted)
                    if tinted { ColorPicker("Tint color", selection: $tint, supportsOpacity: false) }
                    LabeledContent("Corner") { Slider(value: $radius, in: 0...60) }
                    LabeledContent("Padding") { Slider(value: $padding, in: 4...40) }
                }
                Section("Code") {
                    Text(code).font(.caption.monospaced()).textSelection(.enabled)
                    Button("Copy code") { UIPasteboard.general.string = code }
                }
            }
        }
    }

    @ViewBuilder var preview: some View {
        switch item {
        case .slider:
            Slider(value: $value).padding(padding).glassEffect(glass, in: shape).padding()
        case .toggle:
            Toggle("Toggle me", isOn: $on).frame(width: 200).padding(padding).glassEffect(glass, in: shape)
        case .button:
            Button { } label: { Text("Glass Button").font(.headline).padding(padding) }
                .buttonStyle(.plain).glassEffect(glass, in: shape)
        case .card:
            VStack(spacing: 8) {
                Image(systemName: "sparkles").font(.largeTitle)
                Text("Liquid Glass").font(.title2.bold())
            }.padding(padding * 2).glassEffect(glass, in: shape)
        case .picker:
            Picker("Choice", selection: $choice) {
                Text("One").tag(1); Text("Two").tag(2); Text("Three").tag(3)
            }.pickerStyle(.segmented).padding(padding).glassEffect(glass, in: shape).padding()
        case .morph:
            GlassEffectContainer(spacing: 30) {
                HStack(spacing: 20) {
                    if expanded {
                        ForEach(["heart.fill", "star.fill"], id: \.self) { name in
                            Image(systemName: name).frame(width: 60, height: 60)
                                .glassEffect(glass, in: shape).glassEffectID(name, in: space)
                        }
                    }
                    Button { withAnimation(.bouncy) { expanded.toggle() } } label: {
                        Image(systemName: expanded ? "xmark" : "plus").frame(width: 60, height: 60)
                    }.buttonStyle(.plain).glassEffect(glass, in: shape).glassEffectID("main", in: space)
                }
            }
        }
    }

    @ViewBuilder var background: some View {
        switch backdrop {
        case 0:
            ZStack {
                LinearGradient(colors: [.indigo, .pink, .orange], startPoint: .topLeading, endPoint: .bottomTrailing)
                Circle().fill(.cyan).frame(width: 160).offset(x: -90, y: -40)
                Circle().fill(.yellow).frame(width: 120).offset(x: 100, y: 60)
            }
        case 1:
            HStack(spacing: 0) {
                ForEach(0..<20, id: \.self) { i in Rectangle().fill(i % 2 == 0 ? Color.black : Color.white) }
            }
        default:
            Color.black
        }
    }
}

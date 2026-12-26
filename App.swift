import SwiftUI
import UIKit

@main struct GlassLabApp: App {
    var body: some Scene { WindowGroup { ContentView() } }
}

enum Item: String, CaseIterable, Identifiable {
    case slider = "Slider", toggle = "Toggle", button = "Button", card = "Card", picker = "Picker", morph = "Morph"
    case union = "Union", buttons = "Button styles", menu = "Menu", stepper = "Stepper", date = "Date picker"
    var id: Self { self }
}

struct ContentView: View {
    @State private var item = Item.slider
    @State private var style = 0
    @State private var form = 0
    @State private var materialize = false
    @State private var count = 1
    @State private var date = Date()
    @State private var system = false
    @State private var sheet = false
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
        var g: Glass = style == 1 ? .clear : style == 2 ? .identity : .regular
        if tinted { g = g.tint(tint.opacity(0.6)) }
        return g.interactive(interactive)
    }
    var shape: AnyShape {
        switch form {
        case 1: return AnyShape(Capsule())
        case 2: return AnyShape(Circle())
        default: return AnyShape(RoundedRectangle(cornerRadius: radius))
        }
    }

    var code: String {
        var s = ".glassEffect(.\(["regular", "clear", "identity"][style])"
        if tinted {
            var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
            UIColor(tint).getRed(&r, green: &g, blue: &b, alpha: &a)
            s += String(format: ".tint(Color(red: %.2f, green: %.2f, blue: %.2f).opacity(0.6))", r, g, b)
        }
        let shapeCode = form == 1 ? ".capsule" : form == 2 ? ".circle" : ".rect(cornerRadius: \(Int(radius)))"
        return s + ".interactive(\(interactive)), in: \(shapeCode))"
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
                    Picker("Style", selection: $style) {
                        Text("Regular").tag(0); Text("Clear").tag(1); Text("Identity").tag(2)
                    }
                    Picker("Shape", selection: $form) {
                        Text("Rounded").tag(0); Text("Capsule").tag(1); Text("Circle").tag(2)
                    }
                    Toggle("Materialize (Morph)", isOn: $materialize)
                    Toggle("Interactive", isOn: $interactive)
                    Toggle("Tint", isOn: $tinted)
                    if tinted { ColorPicker("Tint color", selection: $tint, supportsOpacity: false) }
                    LabeledContent("Corner") { Slider(value: $radius, in: 0...60) }
                    LabeledContent("Padding") { Slider(value: $padding, in: 4...40) }
                }
                Section("System glass") {
                    Button("Tab bar, toolbar and search") { system = true }
                    Button("Glass sheet") { sheet = true }
                }
                Section("Code") {
                    Text(code).font(.caption.monospaced()).textSelection(.enabled)
                    Button("Copy code") { UIPasteboard.general.string = code }
                }
            }
        }
        .fullScreenCover(isPresented: $system) { SystemDemo() }
        .sheet(isPresented: $sheet) {
            Text("Partial-height sheets are glass").padding().presentationDetents([.fraction(0.3), .large])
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
                                .glassEffectTransition(materialize ? .materialize : .matchedGeometry)
                        }
                    }
                    Button { withAnimation(.bouncy) { expanded.toggle() } } label: {
                        Image(systemName: expanded ? "xmark" : "plus").frame(width: 60, height: 60)
                    }.buttonStyle(.plain).glassEffect(glass, in: shape).glassEffectID("main", in: space)
                }
            }
        case .union:
            GlassEffectContainer {
                HStack(spacing: 8) {
                    ForEach(["sun.max", "moon", "cloud"], id: \.self) { name in
                        Image(systemName: name).frame(width: 60, height: 60)
                            .glassEffect(glass).glassEffectUnion(id: "group", namespace: space)
                    }
                }
            }
        case .buttons:
            VStack(spacing: 20) {
                Button("Glass") {}.buttonStyle(.glass)
                Button("Glass prominent") {}.buttonStyle(.glassProminent)
            }.controlSize(.large).tint(tinted ? tint : .blue)
        case .menu:
            Menu("Open menu") {
                Button("Copy") {}
                Button("Share") {}
                Button("Delete", role: .destructive) {}
            }.padding(padding).glassEffect(glass, in: shape)
        case .stepper:
            Stepper("Count: \(count)", value: $count).frame(width: 220).padding(padding).glassEffect(glass, in: shape)
        case .date:
            DatePicker("Date", selection: $date, displayedComponents: .date)
                .frame(width: 240).padding(padding).glassEffect(glass, in: shape)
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

struct SystemDemo: View {
    @Environment(\.dismiss) private var dismiss
    @State private var query = ""

    var list: some View {
        List(1..<50) { i in Text("Row \(i)").listRowBackground(Color.indigo.opacity(Double(i % 5) / 8)) }
    }

    var body: some View {
        TabView {
            Tab("Home", systemImage: "house") {
                NavigationStack {
                    list.navigationTitle("Scroll me")
                        .toolbar {
                            ToolbarItem(placement: .topBarLeading) { Button("Close") { dismiss() } }
                            ToolbarItem { Button("Like", systemImage: "heart") {} }
                            ToolbarSpacer(.fixed)
                            ToolbarItem { Button("Add", systemImage: "plus") {} }
                        }
                }
            }
            Tab("Stars", systemImage: "star") { list }
            Tab(role: .search) {
                NavigationStack { list.searchable(text: $query) }
            }
        }
        .tabBarMinimizeBehavior(.onScrollDown)
        .tabViewBottomAccessory { Text("Bottom accessory") }
    }
}

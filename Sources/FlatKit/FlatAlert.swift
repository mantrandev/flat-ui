import SwiftUI

public struct FlatAlertAction: Identifiable {
    public enum Role {
        case normal
        case primary
        case cancel
        case destructive
    }

    public let id = UUID()
    public let title: String
    public let role: Role
    public let handler: () -> Void

    public init(_ title: String, role: Role = .normal, handler: @escaping () -> Void = {}) {
        self.title = title
        self.role = role
        self.handler = handler
    }
}

private enum FlatAlertMetrics {
    static let maxWidth: CGFloat = 320
    #if os(macOS)
    static let padding = Spacing.x5
    static let textGap = Spacing.x1
    static let sectionGap = Spacing.x4
    static let buttonGap = Spacing.x2
    static let cardRadius = Radius.lg
    static let controlRadius = Radius.sm
    #else
    static let padding = Spacing.x6
    static let textGap = Spacing.x2
    static let sectionGap = Spacing.x5
    static let buttonGap = Spacing.x3
    static let cardRadius = Radius.xl
    static let controlRadius = Radius.md
    #endif

    static var cardFill: Color {
        #if os(macOS)
        Color(nsColor: .windowBackgroundColor)
        #else
        Color(uiColor: .secondarySystemGroupedBackground)
        #endif
    }
}

private struct FlatAlertButtonStyle: ButtonStyle {
    let role: FlatAlertAction.Role
    let isHovered: Bool
    let needsDarkLabel: Bool

    func makeBody(configuration: Configuration) -> some View {
        let shape = RoundedRectangle(cornerRadius: FlatAlertMetrics.controlRadius)
        configuration.label
            .font(role == .primary || role == .destructive ? .body.bold() : .body)
            .foregroundStyle(labelStyle)
            .multilineTextAlignment(.center)
            .padding(.horizontal, Spacing.x3)
            .padding(.vertical, Spacing.x1)
            .frame(maxWidth: .infinity, minHeight: TouchTarget.hitRegion)
            .background {
                shape.fill(role == .primary ? AnyShapeStyle(.tint) : AnyShapeStyle(.fill.secondary))
                shape.fill(Color.primary.opacity(stateTint(isPressed: configuration.isPressed)))
            }
            .contentShape(.rect)
    }

    private var labelStyle: AnyShapeStyle {
        switch role {
        case .primary: AnyShapeStyle(needsDarkLabel ? Color.black : Color.white)
        case .destructive: AnyShapeStyle(Color.red)
        case .normal, .cancel: AnyShapeStyle(.primary)
        }
    }

    private func stateTint(isPressed: Bool) -> Double {
        if isPressed { return 0.16 }
        return isHovered ? 0.08 : 0
    }
}

private struct FlatAlertButton: View {
    let action: FlatAlertAction
    let dismiss: () -> Void

    @State private var isHovered = false
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.colorSchemeContrast) private var contrast

    var body: some View {
        Button(action.title) {
            action.handler()
            dismiss()
        }
        .buttonStyle(FlatAlertButtonStyle(
            role: action.role,
            isHovered: isHovered,
            needsDarkLabel: colorScheme == .dark && contrast == .increased
        ))
        .onHover { isHovered = $0 }
        .keyboardShortcut(shortcut)
    }

    private var shortcut: KeyboardShortcut? {
        switch action.role {
        case .primary: .defaultAction
        case .cancel: .cancelAction
        case .normal, .destructive: nil
        }
    }
}

public struct FlatAlertCard<Content: View>: View {
    private let title: String
    private let message: String?
    private let actions: [FlatAlertAction]
    private let dismiss: () -> Void
    private let content: Content

    @Environment(\.dynamicTypeSize) private var typeSize
    @AccessibilityFocusState private var isTitleFocused: Bool

    public init(
        title: String,
        message: String? = nil,
        actions: [FlatAlertAction],
        dismiss: @escaping () -> Void,
        @ViewBuilder content: () -> Content
    ) {
        assert(actions.count <= 3)
        self.title = title
        self.message = message
        self.actions = actions
        self.dismiss = dismiss
        self.content = content()
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: FlatAlertMetrics.sectionGap) {
            VStack(alignment: .leading, spacing: FlatAlertMetrics.textGap) {
                Text(title)
                    .font(.headline)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityFocused($isTitleFocused)
                if let message {
                    Text(message)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            content
            buttons
        }
        .padding(FlatAlertMetrics.padding)
        .frame(maxWidth: FlatAlertMetrics.maxWidth)
        .background(FlatAlertMetrics.cardFill, in: .rect(cornerRadius: FlatAlertMetrics.cardRadius))
        .onAppear { isTitleFocused = true }
    }

    @ViewBuilder private var buttons: some View {
        if typeSize.isAccessibilitySize || actions.count > 2 {
            stackedButtons
        } else {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: FlatAlertMetrics.buttonGap) {
                    ForEach(actions) { FlatAlertButton(action: $0, dismiss: dismiss) }
                }
                stackedButtons
            }
        }
    }

    private var stackedButtons: some View {
        VStack(spacing: FlatAlertMetrics.buttonGap) {
            ForEach(actions.reversed()) { FlatAlertButton(action: $0, dismiss: dismiss) }
        }
    }
}

private struct FlatAlertModifier<AlertContent: View>: ViewModifier {
    @Binding var isPresented: Bool
    let title: String
    let message: String?
    let actions: [FlatAlertAction]
    let alertContent: AlertContent

    func body(content: Content) -> some View {
        content
            .overlay {
                if isPresented {
                    ZStack {
                        Color.black.opacity(0.4)
                            .ignoresSafeArea()
                        FlatAlertCard(title: title, message: message, actions: actions, dismiss: dismiss) {
                            alertContent
                        }
                        .padding(Spacing.x6)
                    }
                    .accessibilityElement(children: .contain)
                    .accessibilityAddTraits(.isModal)
                    .accessibilityAction(.escape, cancel)
                    .transition(.opacity)
                }
            }
            .animation(.easeOut(duration: 0.2), value: isPresented)
    }

    private func dismiss() {
        isPresented = false
    }

    private func cancel() {
        actions.first { $0.role == .cancel }?.handler()
        dismiss()
    }
}

public extension View {
    func flatAlert<Content: View>(
        _ title: String,
        isPresented: Binding<Bool>,
        message: String? = nil,
        actions: [FlatAlertAction],
        @ViewBuilder content: () -> Content = { EmptyView() }
    ) -> some View {
        modifier(FlatAlertModifier(
            isPresented: isPresented,
            title: title,
            message: message,
            actions: actions,
            alertContent: content()
        ))
    }

    func flatAlertField(isFocused: Bool) -> some View {
        padding(.horizontal, Spacing.x3)
            .frame(minHeight: TouchTarget.hitRegion)
            .background(
                isFocused ? AnyShapeStyle(.fill) : AnyShapeStyle(.fill.tertiary),
                in: .rect(cornerRadius: FlatAlertMetrics.controlRadius)
            )
    }
}

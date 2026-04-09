import SwiftUI

struct SplashView: View {
    var onFinish: () -> Void

    @State private var logoScale: CGFloat = 0.35
    @State private var logoOpacity: Double = 0
    @State private var ringRotation: Double = 0
    @State private var textOpacity: Double = 0

    var body: some View {
        GeometryReader { geo in
            let side = min(geo.size.width, geo.size.height)
            let ring = AppTheme.splashRingSize(for: side)
            let iconSize = AppTheme.splashLogoSize(for: side)

            ZStack {
                AppTheme.backgroundGradient
                    .ignoresSafeArea()

                VStack(spacing: 20) {
                    ZStack {
                        Circle()
                            .stroke(
                                AngularGradient(
                                    colors: [
                                        Color.accentColor.opacity(0.1),
                                        Color.accentColor.opacity(0.85),
                                        Color.accentColor.opacity(0.1),
                                    ],
                                    center: .center
                                ),
                                lineWidth: 4
                            )
                            .frame(width: ring, height: ring)
                            .rotationEffect(.degrees(ringRotation))

                        Image(systemName: "suitcase.cart.fill")
                            .font(.system(size: iconSize, weight: .semibold))
                            .foregroundColor(.white)
                            .symbolRenderingMode(.hierarchical)
                            .scaleEffect(logoScale)
                            .opacity(logoOpacity)
                            .shadow(color: Color.accentColor.opacity(0.55), radius: 18, y: 8)
                    }

                    VStack(spacing: 6) {
                        Text("Чеклист поездок")
                            .font(.system(.title, design: .rounded).weight(.bold))
                            .foregroundColor(.white)
                            .opacity(textOpacity)
                            .multilineTextAlignment(.center)
                            .minimumScaleFactor(0.75)
                            .lineLimit(2)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.horizontal, 8)

                        Text("Соберитесь без стресса")
                            .font(AppTheme.captionFont())
                            .foregroundColor(AppTheme.secondaryText)
                            .opacity(textOpacity)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 20)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .ignoresSafeArea()
        .onAppear {
            withAnimation(.easeOut(duration: 0.55)) {
                ringRotation = 360
            }
            withAnimation(.spring(response: 0.65, dampingFraction: 0.62, blendDuration: 0.15)) {
                logoScale = 1.0
                logoOpacity = 1
            }
            withAnimation(.easeIn(duration: 0.45).delay(0.35)) {
                textOpacity = 1
            }

            DispatchQueue.main.asyncAfter(deadline: .now() + 2.1) {
                withAnimation(.easeInOut(duration: 0.35)) {
                    onFinish()
                }
            }
        }
    }
}

#if DEBUG
#Preview {
    SplashView {}
}
#endif

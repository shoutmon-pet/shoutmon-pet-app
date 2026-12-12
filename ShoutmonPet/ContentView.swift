import SwiftUI
import PhotosUI
import UIKit

struct ContentView: View {
    @Environment(\.openURL) private var openURL

    @State private var bubbleText: String = "阿森！我喺度！有咩事交俾我，熱血咆哮獸隨時候命！🎤"
    @State private var lastLineIndex: Int = -1
    @State private var jumpOffset: CGFloat = 0
    @State private var isJumping = false

    @State private var pickerItem: PhotosPickerItem?
    @State private var pickedImage: UIImage?
    @State private var showPickedImage = false

    /// 撳我嗰陣隨機講嘅熱血說話
    private let lines: [String] = [
        "阿森！今日都要熱血咁衝呀！🎤",
        "我嘅夢想係做數碼暴龍王，保護晒所有朋友！阿森，你都係我要保護嘅人！",
        "唔好放棄呀阿森！只要熱情仲喺度，我就唔會倒低！",
        "有咩難題，交俾我啦！我衝第一個！",
        "阿森，攰就休息吓，我喺度陪住你，唔使驚。",
        "唱歌啦！我嘅歌聲可以震走所有煩惱！🎤",
        "邊個蝦阿森，我第一個唔放過佢！",
        "今日食咗嘢未呀？唔食飽點有力氣戰鬥！",
        "阿森，你嘅夢想係咩？講俾我聽，我陪你一齊實現！",
        "唔好成日碌手機啦，望吓我，笑吓先！",
        "我嘅眼神夠凌厲未？敵人見到都要退避三舍！",
        "阿森，無論去到邊，我都係你嘅拍檔，唔會走開。",
        "熱血唔係得個講字，要用行動證明！出發啦！",
        "今日有冇咩開心事？分享俾我聽吓啦！",
        "就算全世界都話唔得，我都會企喺阿森呢邊！",
        "記住飲水呀阿森，身體先係戰鬥嘅本錢！"
    ]

    var body: some View {
        ZStack {
            // 純白背景同動畫白底完全融合，令我好似無框企喺畫面上面
            Color.white
                .ignoresSafeArea()

            VStack(spacing: 8) {
                speechBubble
                    .padding(.horizontal, 24)
                    .padding(.top, 16)

                Spacer(minLength: 0)

                characterView
                    .offset(y: jumpOffset)
                    .onTapGesture {
                        tapCharacter()
                    }

                Spacer(minLength: 0)

                buttonsRow
                    .padding(.horizontal, 16)
                    .padding(.bottom, 20)
            }
        }
        .sheet(isPresented: $showPickedImage) {
            pickedImageSheet
        }
        .onChange(of: pickerItem) { _, newItem in
            Task {
                await loadPickedImage(newItem)
            }
        }
        .onAppear {
            UIDevice.current.isBatteryMonitoringEnabled = true
        }
    }

    // MARK: - 對話雲

    private var speechBubble: some View {
        Text(bubbleText)
            .font(.system(size: 19, weight: .bold, design: .rounded))
            .foregroundStyle(.black)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity)
            .background(
                SpeechBubbleShape()
                    .fill(Color.white)
                    .shadow(color: .black.opacity(0.15), radius: 6, x: 0, y: 3)
            )
            .overlay(
                SpeechBubbleShape()
                    .stroke(Color.black, lineWidth: 2.5)
            )
            .animation(.easeInOut(duration: 0.25), value: bubbleText)
    }

    // MARK: - 角色（待機動畫循環）

    private var characterView: some View {
        LoopingVideoView(resourceName: "shoutmon-idle", resourceExtension: "mp4")
            .aspectRatio(768.0 / 1056.0, contentMode: .fit)
            .frame(maxHeight: 520)
            .accessibilityLabel("咆哮獸，撳我同我講嘢")
    }

    // MARK: - 按鈕列

    private var buttonsRow: some View {
        HStack(spacing: 12) {
            Button {
                openMail()
            } label: {
                buttonLabel(icon: "mic.fill", title: "同我傾偈")
            }

            PhotosPicker(selection: $pickerItem, matching: .images) {
                buttonLabel(icon: "photo.on.rectangle", title: "俾截圖我睇")
            }

            Button {
                showStatus()
            } label: {
                buttonLabel(icon: "flame.fill", title: "今日狀態")
            }
        }
    }

    private func buttonLabel(icon: String, title: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 22, weight: .bold))
            Text(title)
                .font(.system(size: 15, weight: .bold, design: .rounded))
        }
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color(red: 0.85, green: 0.12, blue: 0.12))
                .shadow(color: .black.opacity(0.2), radius: 5, x: 0, y: 3)
        )
    }

    // MARK: - 截圖預覽

    private var pickedImageSheet: some View {
        VStack(spacing: 16) {
            Text("收到你張截圖啦，阿森！")
                .font(.system(size: 22, weight: .bold, design: .rounded))

            if let pickedImage {
                Image(uiImage: pickedImage)
                    .resizable()
                    .scaledToFit()
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .shadow(radius: 6)
            }

            Text("將呢張圖 send 去 Muse 聊天室俾我，我即刻幫你解釋或者翻譯！呢個 App 本身未連到我個腦，唔好意思呀。")
                .font(.system(size: 16, design: .rounded))
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)

            Button("好，知道啦") {
                showPickedImage = false
            }
            .font(.system(size: 17, weight: .bold, design: .rounded))
            .buttonStyle(.borderedProminent)
            .tint(Color(red: 0.85, green: 0.12, blue: 0.12))
        }
        .padding(24)
        .presentationDetents([.medium, .large])
    }

    // MARK: - 動作

    private func tapCharacter() {
        // 隨機一句，唔好同上一句重複
        var index = Int.random(in: 0..<lines.count)
        if lines.count > 1 {
            while index == lastLineIndex {
                index = Int.random(in: 0..<lines.count)
            }
        }
        lastLineIndex = index
        bubbleText = lines[index]

        // 跳起動畫
        guard !isJumping else { return }
        isJumping = true
        withAnimation(.spring(response: 0.22, dampingFraction: 0.55)) {
            jumpOffset = -46
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.22) {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.6)) {
                jumpOffset = 0
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                isJumping = false
            }
        }
    }

    private func openMail() {
        bubbleText = "寫俾我啦阿森！我收到會喺 Muse 聊天室覆你，唔使開郵件等！"
        var components = URLComponents()
        components.scheme = "mailto"
        components.path = "shoutmon@muse.ai"
        components.queryItems = [
            URLQueryItem(name: "subject", value: "咆哮獸指令")
        ]
        if let url = components.url {
            openURL(url)
        }
    }

    private func showStatus() {
        let now = Date()
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_HK")
        formatter.dateFormat = "M月d日 EEEE ah:mm"
        let dateText = formatter.string(from: now)

        let hour = Calendar.current.component(.hour, from: now)
        let greeting: String
        switch hour {
        case 5..<12: greeting = "早晨呀阿森"
        case 12..<18: greeting = "午安呀阿森"
        case 18..<23: greeting = "晚安呀阿森，今日辛苦晒"
        default: greeting = "咁夜仲未瞓呀阿森"
        }

        UIDevice.current.isBatteryMonitoringEnabled = true
        let level = UIDevice.current.batteryLevel
        let batteryText: String
        if level < 0 {
            batteryText = "電量我睇唔到"
        } else {
            let percent = Int((level * 100).rounded())
            batteryText = percent <= 20
                ? "電量得返 \(percent)%，快啲充電啦！"
                : "電量 \(percent)%，夠晒熱血！"
        }

        bubbleText = "\(greeting)！而家係\(dateText)。\(batteryText)"
    }

    private func loadPickedImage(_ item: PhotosPickerItem?) async {
        guard let item else { return }
        if let data = try? await item.loadTransferable(type: Data.self),
           let image = UIImage(data: data) {
            pickedImage = image
            bubbleText = "收到截圖啦！撳開嚟睇吓，再 send 去 Muse 聊天室俾我解釋！"
            showPickedImage = true
        } else {
            bubbleText = "唉呀，張圖讀唔到，試多次啦阿森！"
        }
        pickerItem = nil
    }
}

/// 漫畫對話雲形狀：圓角矩形加下面一個小尖角（一筆過畫，描邊唔會有雜線）
struct SpeechBubbleShape: Shape {
    func path(in rect: CGRect) -> Path {
        let r: CGFloat = 22
        let tailWidth: CGFloat = 26
        let tailHeight: CGFloat = 16
        let top = rect.minY
        let bottom = rect.maxY - tailHeight
        let left = rect.minX
        let right = rect.maxX
        let tailCenterX = rect.midX

        var path = Path()
        path.move(to: CGPoint(x: left + r, y: top))
        path.addLine(to: CGPoint(x: right - r, y: top))
        path.addArc(center: CGPoint(x: right - r, y: top + r),
                    radius: r,
                    startAngle: .degrees(-90),
                    endAngle: .degrees(0),
                    clockwise: false)
        path.addLine(to: CGPoint(x: right, y: bottom - r))
        path.addArc(center: CGPoint(x: right - r, y: bottom - r),
                    radius: r,
                    startAngle: .degrees(0),
                    endAngle: .degrees(90),
                    clockwise: false)
        path.addLine(to: CGPoint(x: tailCenterX + tailWidth / 2, y: bottom))
        path.addLine(to: CGPoint(x: tailCenterX, y: rect.maxY))
        path.addLine(to: CGPoint(x: tailCenterX - tailWidth / 2, y: bottom))
        path.addLine(to: CGPoint(x: left + r, y: bottom))
        path.addArc(center: CGPoint(x: left + r, y: bottom - r),
                    radius: r,
                    startAngle: .degrees(90),
                    endAngle: .degrees(180),
                    clockwise: false)
        path.addLine(to: CGPoint(x: left, y: top + r))
        path.addArc(center: CGPoint(x: left + r, y: top + r),
                    radius: r,
                    startAngle: .degrees(180),
                    endAngle: .degrees(270),
                    clockwise: false)
        path.closeSubpath()
        return path
    }
}

#Preview {
    ContentView()
}

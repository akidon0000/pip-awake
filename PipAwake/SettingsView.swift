import SwiftUI

struct SettingsView: View {
    @Bindable var settings: AppSettings

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    FramePreview(style: settings.frameStyle)
                } header: {
                    Text("プレビュー")
                } footer: {
                    Text("実際の映像と同じ比率で表示しています。")
                }

                Section {
                    ForEach(SizeTemplate.allCases) { template in
                        templateRow(template)
                    }
                } header: {
                    Text("テンプレート")
                } footer: {
                    Text("変更は次に開始したときから反映されます。小窓の位置は、開始したあとに指で動かして決めます。")
                }

                Section {
                    DisclosureGroup("自分で調整する") {
                        heightRow
                        ratioRow
                        LabeledContent(
                            "映像の大きさ",
                            value: "\(settings.frameWidth) × \(settings.frameHeight) px"
                        )
                    }
                } footer: {
                    Text("比率は横幅 ÷ 高さです。小窓の形は比率で決まります。")
                }
            }
            .navigationTitle("設定")
        }
    }

    private func templateRow(_ template: SizeTemplate) -> some View {
        let isSelected = settings.selectedTemplate == template
        return Button {
            settings.apply(template)
        } label: {
            HStack(spacing: 12) {
                RoundedRectangle(cornerRadius: 2)
                    .aspectRatio(template.style.aspectRatio, contentMode: .fit)
                    .frame(width: 48, height: 28)
                VStack(alignment: .leading, spacing: 2) {
                    Text(template.title)
                    Text(template.detail)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                if isSelected {
                    Image(systemName: "checkmark")
                        .foregroundStyle(.tint)
                }
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var heightRange: ClosedRange<Double> {
        Double(AppSettings.heightRange.lowerBound)...Double(AppSettings.heightRange.upperBound)
    }

    private var heightBinding: Binding<Double> {
        Binding(
            get: { Double(settings.frameHeight) },
            set: { settings.frameHeight = Int($0.rounded()) }
        )
    }

    private var heightRow: some View {
        VStack(alignment: .leading) {
            LabeledContent("高さ", value: "\(settings.frameHeight) px")
            Slider(value: heightBinding, in: heightRange, step: 1)
                .accessibilityLabel("高さ")
                .accessibilityValue("\(settings.frameHeight) ピクセル")
        }
    }

    private var ratioRow: some View {
        let ratioText = settings.frameRatio.formatted(.number.precision(.fractionLength(1)))
        return VStack(alignment: .leading) {
            LabeledContent("横幅の比率", value: "\(ratioText) : 1")
            Slider(value: $settings.frameRatio, in: AppSettings.ratioRange, step: 0.1)
                .accessibilityLabel("横幅の比率")
                .accessibilityValue("\(ratioText) 対 1")
        }
    }
}

import SwiftUI

struct PrinciplesView: View {

    private struct Swap: Identifiable {
        let id = UUID()
        let before: String
        let after: String
        let why: String
    }

    private let swaps: [Swap] = [
        Swap(before: String(localized: "괜찮아질 거야"),
             after: String(localized: "지금은 안 괜찮은 게 당연해"),
             why: String(localized: "미래를 약속하는 대신 현재를 인정합니다.")),
        Swap(before: String(localized: "그래도 너는 ○○ 있잖아"),
             after: String(localized: "그렇게 느낄 만하네"),
             why: String(localized: "감정에 반박하지 않습니다.")),
        Swap(before: String(localized: "내 친구도 비슷했는데…"),
             after: String(localized: "더 얘기해봐, 그래서 어떻게 됐어?"),
             why: String(localized: "이야기의 주인공을 돌려줍니다.")),
        Swap(before: String(localized: "왜 그렇게까지 생각해?"),
             after: String(localized: "어느 부분이 제일 힘들어?"),
             why: String(localized: "심문 대신 초대가 됩니다.")),
        Swap(before: String(localized: "울지 마"),
             after: String(localized: "울어도 돼"),
             why: String(localized: "슬픔은 표현될수록 짧아집니다.")),
        Swap(before: String(localized: "필요하면 연락해"),
             after: String(localized: "내일 저녁 7시에 밥 사러 갈게, 싫으면 말해"),
             why: String(localized: "상대가 결정할 일을 남기지 않습니다.")),
        Swap(before: String(localized: "힘내"),
             after: String(localized: "지금 제일 버거운 게 뭐야?"),
             why: String(localized: "부담을 더 얹지 않습니다.")),
    ]

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(Signal.allCases.filter(\.isHelpful)) { signal in
                        principleRow(signal)
                    }
                } header: {
                    Text("이 앱이 높게 보는 것")
                }

                Section {
                    ForEach(Signal.allCases.filter { !$0.isHelpful }) { signal in
                        principleRow(signal)
                    }
                } header: {
                    Text("이 앱이 감점하는 것")
                }

                Section {
                    ForEach(swaps) { swap in
                        VStack(alignment: .leading, spacing: 6) {
                            Text("\u{201C}\(swap.before)\u{201D}")
                                .font(.body)
                                .strikethrough(true, color: Theme.poor.opacity(0.5))
                                .foregroundStyle(Theme.poor)
                            Text("\u{201C}\(swap.after)\u{201D}")
                                .font(.body.weight(.medium))
                                .foregroundStyle(Theme.good)
                            Text(swap.why)
                                .font(.body)
                                .foregroundStyle(Theme.muted)
                        }
                        .padding(.vertical, 4)
                    }
                } header: {
                    Text("바로 쓰는 치환표")
                }

                Section {
                    Text("조언하고 싶은 충동이 들면 먼저 물어보세요. \u{201C}그냥 들어주면 될까, 아니면 같이 방법 생각해볼까?\u{201D} 이 한 문장이 위로가 어긋나는 경우의 대부분을 막아줍니다.")
                        .font(.body)
                    Text("상대를 빨리 괜찮게 만들려는 조급함은 대개 상대의 고통을 보는 내가 불편해서 생깁니다. 그 불편함을 견디고 옆에 있는 것 자체가 위로의 본체입니다.")
                        .font(.body)
                } header: {
                    Text("기억할 두 가지")
                }

                Section {
                    Text("이 앱은 표현 패턴만 봅니다. 말투, 표정, 침묵의 길이, 두 사람이 쌓아온 시간처럼 실제로 더 중요한 것들은 점수에 들어가지 않습니다. 점수를 올리는 연습이 아니라, 내가 어떤 말버릇을 가졌는지 알아채는 도구로 쓰세요.")
                        .font(.body)
                        .foregroundStyle(Theme.muted)
                    Text("주변에 오래 힘들어하는 사람이 있다면, 위로와 별개로 전문가의 도움을 함께 권하는 것이 좋습니다. 듣는 사람 한 명이 감당해야 할 몫에는 한계가 있습니다.")
                        .font(.body)
                        .foregroundStyle(Theme.muted)
                } header: {
                    Text("이 앱의 한계")
                }
            }
            .navigationTitle("원칙")
        }
    }

    private func principleRow(_ signal: Signal) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Label(signal.label, systemImage: signal.symbolName)
                .font(.body.weight(.semibold))
                .foregroundStyle(signal.isHelpful ? Theme.good : Theme.poor)
            Text(signal.explanation)
                .font(.body)
                .foregroundStyle(Theme.muted)
        }
        .padding(.vertical, 3)
    }
}

#Preview {
    PrinciplesView()
}

import Foundation
import LeeoKit

/// LeeoKit 계약. 의견 · 리뷰 요청 · 사용 통계 · 크래시 진단이 여기서 켜진다.
/// 연습한 말과 점수는 개발자에게 보내지 않는다. 기기와 사용자 본인의 iCloud 백업에만 남는다.
enum ComfortSpec: LeeoAppSpec {
    static let appName = "위로 연습"
    static let developerEmail = "leeo@kakao.com"

    static let feedback = LeeoFeedbackConfig(
        containerIdentifier: "iCloud.com.Ysoup.FeedbackHub",
        appIdentifier: "com.leeo.comfortcoach"
    )

    static let legal = LeeoLegalConfig(
        privacyURL: URL(string: String(localized: "https://m1zz.github.io/ComfortCoach/ko/privacy.html"))!,
        supportURL: URL(string: String(localized: "https://m1zz.github.io/ComfortCoach/ko/support.html"))!,
        createsAccounts: false
    )

    static let monetization = LeeoMonetization.free
    static let analytics: any LeeoAnalytics = LeeoUsageAnalytics(spec: ComfortSpec.self)

    static let capabilities = LeeoCapabilities(
        implemented: [.crashReporting, .analytics, .feedbackChannel, .policyLinks, .supportPage, .darkMode, .automatedTests],
        notApplicable: [
            .accountDeletion: "계정이 없다.",
            .pushNotifications: "스스로 열어 연습하는 앱이라 알림을 보내지 않는다.",
        ]
    )

    /// 설정 ▸ 앞으로 만들 기능. id 는 바꾸지 않는다.
    static var roadmap: [LeeoRoadmapItem] {[
        .init(id: "case.custom", status: .building,
              title: String(localized: "내 상황으로 연습하기"),
              detail: String(localized: "실제로 위로하고 싶은 사람의 이야기를 적고 연습합니다."),
              preview: true),
        .init(id: "voice.pace", status: .planned,
              title: String(localized: "말의 속도와 멈춤 보기"),
              detail: String(localized: "무슨 말을 했는지뿐 아니라 얼마나 천천히 말했는지도 짚어 줍니다.")),
    ]}
}

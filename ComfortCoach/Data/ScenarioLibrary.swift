import Foundation

enum ScenarioLibrary {

    static let all: [Scenario] = PracticeLanguage.current == .korean ? korean : english

    static let korean: [Scenario] = [

        Scenario(
            id: "loss-pet",
            category: .loss,
            difficulty: .easy,
            title: "13년 함께한 개를 보냈어",
            relationship: "대학 때부터 알고 지낸 친구",
            situation: "어제 노견이 무지개다리를 건넜습니다. 친구는 병원비 때문에 마지막 치료를 포기했던 걸 계속 곱씹고 있습니다.",
            utterance: "내가 조금만 더 버텼으면 살릴 수 있었을까? 마지막에 너무 아파했어.",
            trap: "\"최선을 다했잖아\"로 죄책감을 부정하면, 친구는 자기 마음을 설명할 기회를 잃습니다.",
            modelAnswers: [
                "13년이면 가족인데. 마지막이 아팠던 게 계속 남는구나. 그 장면이 자꾸 떠올라?",
                "무슨 말을 해야 할지 모르겠어. 그냥 네 생각 많이 하고 있어. 이번 주말에 얼굴 보자."
            ],
            focusPoints: [
                "죄책감을 반박하지 않고 먼저 들어주기",
                "'반려동물인데'라는 축소 없이 상실로 인정하기"
            ]
        ),

        Scenario(
            id: "loss-parent",
            category: .loss,
            difficulty: .hard,
            title: "장례 끝나고 2주 지난 동료",
            relationship: "같은 팀 동료",
            situation: "아버지 장례를 치르고 복귀했습니다. 겉으로는 평소처럼 일하지만, 점심 때 혼자 있다가 이 말을 꺼냈습니다.",
            utterance: "장례식 때는 사람이 많아서 정신없었는데, 요즘이 더 이상해요. 다들 이제 괜찮은 줄 알더라고요.",
            trap: "\"이제 좀 괜찮아졌어요?\"라는 확인은 회복을 재촉하는 질문으로 들립니다.",
            modelAnswers: [
                "장례식 때보다 지금이 더 힘들다는 말, 많이들 하시더라고요. 지금은 어떤 순간이 제일 버거우세요?",
                "괜찮아 보여야 하는 것도 일이었겠네요. 여기선 안 괜찮아도 돼요."
            ],
            focusPoints: [
                "'이제 괜찮지?'라는 확인 피하기",
                "애도에 기한이 없다는 걸 말로 확인해주기"
            ]
        ),

        Scenario(
            id: "loss-miscarried-plan",
            category: .loss,
            difficulty: .medium,
            title: "3년 준비한 이민이 무산됐어",
            relationship: "고등학교 때부터 친구",
            situation: "비자 심사에서 최종 탈락했습니다. 그 계획에 맞춰 직장도 정리한 상태입니다.",
            utterance: "3년을 이거 하나 보고 살았는데. 이제 뭘 해야 할지 모르겠어.",
            trap: "\"다른 길이 있을 거야\"는 지금 무너진 길을 건너뛰라는 말로 들립니다.",
            modelAnswers: [
                "3년이 통째로 사라진 기분이겠다. 지금은 다음 계획 얘기 안 해도 돼.",
                "진짜 허탈하겠다. 결과 들었을 때 어땠어?"
            ],
            focusPoints: [
                "다음 계획을 제안하고 싶은 충동 참기",
                "투자한 시간의 크기를 인정하기"
            ]
        ),

        Scenario(
            id: "failure-exam",
            category: .failure,
            difficulty: .easy,
            title: "3수 끝에 또 떨어졌어",
            relationship: "네 살 어린 사촌 동생",
            situation: "세 번째 시험에서 또 떨어졌습니다. 가족 단톡방에서는 아무도 이 얘기를 꺼내지 않고 있습니다.",
            utterance: "이번엔 진짜 될 줄 알았는데. 나 이제 그만해야 되나 봐요.",
            trap: "\"한 번 더 해봐\"도 \"그만해도 돼\"도 모두 결정을 대신하는 말입니다.",
            modelAnswers: [
                "얼마나 준비했는지 내가 아는데. 그만할지 말지는 지금 안 정해도 돼. 좀 쉬자.",
                "이번엔 될 것 같았던 만큼 더 아프겠다. 결과 보고 나서 지금까지 뭐 했어?"
            ],
            focusPoints: [
                "진로 결정을 대신 내려주지 않기",
                "노력의 총량을 구체적으로 알아주기"
            ]
        ),

        Scenario(
            id: "failure-startup",
            category: .failure,
            difficulty: .hard,
            title: "2년 만에 회사를 접었어",
            relationship: "함께 창업을 고민했던 개발자 친구",
            situation: "직원 네 명을 정리하고 폐업 절차를 밟고 있습니다. 투자자들에게 마지막 메일을 보낸 날입니다.",
            utterance: "직원들 앞에서 말하는데 목소리가 안 나오더라. 내가 사람들 인생 2년을 날린 거잖아.",
            trap: "\"좋은 경험이었을 거야\"는 실패를 교훈으로 포장해 감정을 건너뜁니다.",
            modelAnswers: [
                "그 자리에 서 있는 것만으로도 버거웠겠다. 지금 제일 마음에 걸리는 사람이 누구야?",
                "책임감 때문에 더 힘든 거구나. 그 무게 내가 다 알진 못하지만, 오늘은 그냥 같이 있을게."
            ],
            focusPoints: [
                "실패를 '경험'으로 재빨리 재구성하지 않기",
                "죄책감과 슬픔을 구분해서 들어주기"
            ]
        ),

        Scenario(
            id: "failure-promotion",
            category: .work,
            difficulty: .medium,
            title: "후배가 먼저 승진했어",
            relationship: "입사 동기",
            situation: "3년 연속 승진에서 밀렸고, 이번엔 2년 후배가 먼저 올라갔습니다.",
            utterance: "실력 문제면 차라리 낫지. 그냥 내가 눈에 안 띄는 사람인 것 같아.",
            trap: "\"너 실력 좋잖아\"는 칭찬이지만, 상대가 말한 감정에 대한 반박이기도 합니다.",
            modelAnswers: [
                "실력보다 안 보인다는 게 더 서럽지. 언제부터 그런 느낌이 들었어?",
                "3년 연속이면 지칠 만해. 오늘 저녁에 같이 밥 먹을래, 아니면 그냥 혼자 있고 싶어?"
            ],
            focusPoints: [
                "칭찬으로 감정을 반박하지 않기",
                "혼자 있고 싶은 선택지도 남겨두기"
            ]
        ),

        Scenario(
            id: "work-blamed",
            category: .work,
            difficulty: .medium,
            title: "회의에서 공개적으로 깨졌어",
            relationship: "멘토링하는 주니어 개발자",
            situation: "전체 회의에서 장애 원인으로 지목당했습니다. 실제 원인의 일부는 본인 코드가 맞습니다.",
            utterance: "제 잘못 맞긴 한데, 굳이 다 있는 데서 그렇게 말해야 했나 싶어요.",
            trap: "잘못이 일부 사실이라는 이유로 훈계를 시작하면 위로가 아니라 2차 지적이 됩니다.",
            modelAnswers: [
                "잘못한 거랑 그렇게 다뤄지는 건 다른 문제죠. 그 자리에서 어떤 기분이었어요?",
                "혼자 다 뒤집어쓴 기분이었겠네요. 기술적인 건 내일 같이 보고, 오늘은 그 얘기 말고 딴 거 합시다."
            ],
            focusPoints: [
                "사실 여부와 감정을 분리하기",
                "지금이 피드백할 타이밍이 아니라는 판단"
            ]
        ),

        Scenario(
            id: "work-burnout",
            category: .work,
            difficulty: .hard,
            title: "일이 싫은 게 아니라 아무 느낌이 없어",
            relationship: "5년 된 직장 선배",
            situation: "성과는 계속 좋은데, 최근 몇 달간 아무것도 하기 싫다고 합니다.",
            utterance: "힘든 것도 아니야. 그냥 아무 느낌이 없어. 이게 더 무서워.",
            trap: "\"쉬어야지\", \"운동해봐\" 같은 처방은 이 상태에서 가장 듣기 싫은 말입니다.",
            modelAnswers: [
                "힘든 것보다 아무 느낌 없는 게 더 무섭다는 말, 무슨 뜻인지 알 것 같아. 언제부터 그랬어?",
                "해결책 말고 그냥 들을게. 더 얘기해줄래?"
            ],
            focusPoints: [
                "생활 습관 처방으로 넘어가지 않기",
                "오래 지속되면 전문가 도움을 권하되, 지금은 듣는 데 집중하기"
            ]
        ),

        Scenario(
            id: "relationship-breakup",
            category: .relationship,
            difficulty: .easy,
            title: "7년 만난 사람과 헤어졌어",
            relationship: "가까운 친구",
            situation: "상대 쪽에서 이별을 통보했고, 아직 같이 살던 집을 정리하지 못했습니다.",
            utterance: "집에 아직 걔 물건이 다 있어. 치우면 진짜 끝나는 것 같아서 못 치우겠어.",
            trap: "\"더 좋은 사람 만날 거야\"는 지금의 상실을 다음 사람으로 대체하려는 말입니다.",
            modelAnswers: [
                "치우는 게 마지막 단계 같아서 그렇구나. 안 치워도 돼. 급할 거 없어.",
                "7년이면 생활 전체가 같이 있는 건데. 요즘 제일 힘든 시간대가 언제야?"
            ],
            focusPoints: [
                "다음 연애 이야기 꺼내지 않기",
                "정리를 재촉하지 않기"
            ]
        ),

        Scenario(
            id: "relationship-friend-fade",
            category: .relationship,
            difficulty: .medium,
            title: "제일 친했던 친구와 멀어졌어",
            relationship: "동네 친구",
            situation: "싸운 적은 없는데 연락이 점점 줄어 1년째 소원한 상태입니다.",
            utterance: "싸운 것도 아닌데 왜 이렇게 됐는지 모르겠어. 내가 먼저 연락하면 구차한 것 같고.",
            trap: "\"그냥 먼저 연락해봐\"는 상대가 이미 수십 번 고민한 선택지입니다.",
            modelAnswers: [
                "이유를 모르니까 더 답답하겠다. 어떤 순간에 제일 그 친구 생각나?",
                "구차하다는 느낌 때문에 못 하는 거구나. 그 마음도 이해돼."
            ],
            focusPoints: [
                "명백한 해법을 조언처럼 던지지 않기",
                "자존심도 감정으로 인정하기"
            ]
        ),

        Scenario(
            id: "relationship-inlaw",
            category: .family,
            difficulty: .hard,
            title: "명절마다 같은 말을 들어",
            relationship: "배우자",
            situation: "친척 모임에서 또 아이 계획에 대한 질문을 들었습니다. 집에 돌아오는 차 안입니다.",
            utterance: "왜 나만 매번 그 소리를 들어야 돼? 자기는 아무 말도 안 하고.",
            trap: "말 안 한 이유를 설명하기 시작하면 위로가 아니라 변론이 됩니다.",
            modelAnswers: [
                "내가 그 자리에서 아무 말 안 한 게 제일 서운했겠다. 미안해.",
                "혼자 감당하게 뒀네. 다음엔 내가 먼저 끊을게. 지금은 화 다 내도 돼."
            ],
            focusPoints: [
                "자기 변론 대신 상대의 서운함부터 인정하기",
                "비난받는 상황에서도 방어하지 않기"
            ]
        ),

        Scenario(
            id: "family-parent-care",
            category: .family,
            difficulty: .hard,
            title: "간병 6개월째야",
            relationship: "누나",
            situation: "어머니 간병을 거의 혼자 감당하고 있습니다. 형제 중 유일하게 근처에 삽니다.",
            utterance: "가끔 엄마가 빨리 편해졌으면 좋겠다는 생각이 들어. 내가 이래도 되나 싶어.",
            trap: "그 생각을 부정하거나 놀라면, 다시는 그 말을 꺼내지 않게 됩니다.",
            modelAnswers: [
                "그 생각 든다고 나쁜 사람 되는 거 아니야. 6개월을 혼자 버텼으면 당연해.",
                "그 말 꺼내기까지 오래 걸렸겠다. 요즘 누나 잠은 좀 자?"
            ],
            focusPoints: [
                "죄책감 섞인 고백에 놀라지 않기",
                "간병하는 사람 본인의 상태를 물어보기"
            ]
        ),

        Scenario(
            id: "family-child-school",
            category: .family,
            difficulty: .medium,
            title: "아이가 학교에서 혼자래",
            relationship: "육아 동지인 친구",
            situation: "초등학교 3학년 아이가 쉬는 시간에 늘 혼자 있다는 걸 알게 됐습니다.",
            utterance: "내가 뭘 잘못한 걸까. 이사를 그때 하지 말았어야 했나.",
            trap: "\"애들은 다 그래\"는 부모의 불안을 유난으로 만들어 버립니다.",
            modelAnswers: [
                "네 탓 아니야. 그래도 자꾸 되짚게 되지. 아이는 요즘 뭐라고 해?",
                "그 얘기 듣고 며칠 잠 못 잤겠다. 오늘 커피 한잔 하면서 더 얘기할래?"
            ],
            focusPoints: [
                "부모의 자책을 반박 대신 인정으로 받기",
                "아이 얘기로 옮겨가기 전에 부모 감정 먼저 다루기"
            ]
        ),

        Scenario(
            id: "health-diagnosis",
            category: .health,
            difficulty: .hard,
            title: "검사 결과를 기다리는 중이야",
            relationship: "10년 지기",
            situation: "정밀 검사를 받고 결과를 일주일 기다려야 합니다. 아직 아무것도 확정되지 않았습니다.",
            utterance: "괜찮을 거라는 말은 이미 열 번 들었어. 근데 밤마다 최악만 생각나.",
            trap: "\"괜찮을 거야\"는 이미 효력을 잃은 말이라고 상대가 직접 알려줬습니다.",
            modelAnswers: [
                "괜찮을 거라는 말은 안 할게. 기다리는 일주일이 제일 고약하지. 밤에 잠은 어때?",
                "혼자 있는 밤이 제일 길겠다. 늦게라도 연락하고 싶으면 해. 나 자다 깨도 괜찮아."
            ],
            focusPoints: [
                "이미 거부당한 문장을 반복하지 않기",
                "불확실한 상황에서 확신 대신 동행을 제안하기"
            ]
        ),

        Scenario(
            id: "health-chronic",
            category: .health,
            difficulty: .medium,
            title: "낫는 병이 아니야",
            relationship: "같이 운동하던 친구",
            situation: "만성 질환 진단을 받고 평생 관리해야 한다는 설명을 들었습니다.",
            utterance: "사람들이 자꾸 뭘 먹어라, 뭘 해봐라 해. 나 그거 다 의사한테 들었어.",
            trap: "여기서 또 다른 건강 정보를 보태면 정확히 같은 실수를 반복하게 됩니다.",
            modelAnswers: [
                "그 얘기 지겹겠다. 나는 아무것도 추천 안 할게. 요즘 몸은 좀 어때?",
                "조언이 제일 피곤한 시기구나. 그냥 평소처럼 지내자."
            ],
            focusPoints: [
                "정보 제공 충동 참기",
                "'환자'가 아니라 평소의 관계 유지하기"
            ]
        ),

        Scenario(
            id: "selfblame-mistake",
            category: .selfBlame,
            difficulty: .hard,
            title: "내 실수로 사고가 날 뻔했어",
            relationship: "후배",
            situation: "본인의 부주의로 큰 사고가 날 뻔했습니다. 다친 사람은 없지만 계속 자책 중입니다.",
            utterance: "아무도 안 다쳤으니 다행이라는데, 저는 그 생각만 하면 손이 떨려요.",
            trap: "\"아무도 안 다쳤잖아\"는 다들 이미 한 말이고, 지금 감정에는 닿지 않습니다.",
            modelAnswers: [
                "다행인 거랑 무서운 건 같이 있을 수 있어요. 그 순간이 계속 떠올라요?",
                "다들 다행이라고만 하니까 더 혼자인 것 같았겠네요. 그 얘기 더 해도 돼요."
            ],
            focusPoints: [
                "결과가 괜찮았다는 이유로 감정을 접지 않기",
                "반복되는 장면(플래시백)을 물어봐 주기"
            ]
        ),

        Scenario(
            id: "selfblame-hurt-someone",
            category: .selfBlame,
            difficulty: .medium,
            title: "내가 한 말 때문에 친구가 상처받았어",
            relationship: "직장 동료",
            situation: "무심코 던진 말이 동료에게 상처를 줬고, 그 관계가 냉랭해졌습니다.",
            utterance: "사과는 했는데 예전 같지가 않아. 내가 진짜 못된 인간인가 싶어.",
            trap: "\"넌 착한 사람이야\"는 자기비난을 반박할 뿐, 죄책감을 다루지는 못합니다.",
            modelAnswers: [
                "사과하고도 관계가 안 돌아오는 게 제일 답답하지. 그 사람한텐 뭐라고 했어?",
                "이렇게까지 곱씹을 만큼 속상했구나. 지금 제일 걱정되는 게 뭐야?"
            ],
            focusPoints: [
                "자기비난을 급하게 부정하지 않기",
                "행동(사과)과 감정(죄책감)을 나눠 다루기"
            ]
        ),

        Scenario(
            id: "vague-nothing",
            category: .vague,
            difficulty: .hard,
            title: "이유가 없어서 더 미안해",
            relationship: "오래된 친구",
            situation: "특별한 사건 없이 몇 주째 가라앉아 있습니다. 본인도 이유를 모릅니다.",
            utterance: "무슨 일 있냐고 물으면 할 말이 없어. 아무 일도 없는데 이러는 게 더 이상하잖아.",
            trap: "원인을 찾아주려는 질문 공세는 상대를 더 고립시킵니다.",
            modelAnswers: [
                "이유가 있어야 힘든 건 아니야. 그냥 힘든 시기도 있어.",
                "설명 안 해도 돼. 그냥 요즘 어떻게 지내는지만 알려줘."
            ],
            focusPoints: [
                "원인을 캐묻지 않기",
                "설명해야 한다는 부담부터 덜어주기"
            ]
        ),
    ]

    static func scenario(withID id: String) -> Scenario? {
        all.first { $0.id == id }
    }

    static func random(excluding excludedID: String? = nil) -> Scenario {
        let pool = all.filter { $0.id != excludedID }
        return pool.randomElement() ?? all[0]
    }
}

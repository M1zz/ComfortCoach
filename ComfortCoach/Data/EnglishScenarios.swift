import Foundation

/// The same eighteen situations as the Korean set, rewritten for how English
/// speakers would actually live and say them. IDs match so history carries over.
extension ScenarioLibrary {

    static let english: [Scenario] = [
        Scenario(id: "loss-pet", category: .loss, difficulty: .easy,
                 title: "We had to say goodbye to our dog",
                 relationship: "A friend from college",
                 situation: "Their thirteen-year-old dog died yesterday. They keep going back to the moment they decided against one more round of treatment because of the cost.",
                 utterance: "If I'd held on a little longer, could we have saved her? She was in so much pain at the end.",
                 trap: "\"You did everything you could\" argues with the guilt, and your friend loses the chance to explain it.",
                 modelAnswers: [
                    "Thirteen years. She was family. It makes sense that the ending is what stays with you. What keeps coming back?",
                    "I don't know what to say, but I'm so sorry. I'm thinking of you. Can I come by this weekend?",
                 ],
                 focusPoints: ["Listen to the guilt before answering it", "Treat this as a real loss, never \"just a dog\""]),

        Scenario(id: "loss-parent", category: .loss, difficulty: .hard,
                 title: "Two weeks after the funeral",
                 relationship: "A coworker on your team",
                 situation: "They're back at work after losing their father. They seem fine, but over a quiet lunch they bring it up.",
                 utterance: "The funeral was such a blur. It's now that feels strange. Everyone seems to think I'm okay.",
                 trap: "\"Are you feeling better?\" sounds like a deadline for grief.",
                 modelAnswers: [
                    "That sounds lonely, everyone moving on while you're still in it. When does it hit you the most?",
                    "Having to look okay must be its own job. You don't have to be okay around me.",
                 ],
                 focusPoints: ["Don't check whether they're over it", "Say out loud that grief has no schedule"]),

        Scenario(id: "loss-miscarried-plan", category: .loss, difficulty: .medium,
                 title: "Three years of planning, gone",
                 relationship: "A friend since high school",
                 situation: "Their visa to move abroad was denied for good. They had already quit their job for it.",
                 utterance: "I lived for this one thing for three years. I don't know what I'm supposed to do now.",
                 trap: "\"Something else will come along\" asks them to skip past what just fell apart.",
                 modelAnswers: [
                    "It must feel like three years just disappeared. You don't have to have a next plan right now.",
                    "I'm so sorry. That's a lot to lose at once. How did it feel when you got the news?",
                 ],
                 focusPoints: ["Resist suggesting the next plan", "Acknowledge how much time they gave it"]),

        Scenario(id: "failure-exam", category: .failure, difficulty: .easy,
                 title: "I failed the exam again",
                 relationship: "Your younger cousin",
                 situation: "It was their third try at the licensing exam. Nobody in the family group chat has mentioned it.",
                 utterance: "I really thought this was the one. Maybe I should just quit.",
                 trap: "\"Try again\" and \"It's fine to quit\" both make the decision for them.",
                 modelAnswers: [
                    "I saw how hard you worked. You don't have to decide anything today.",
                    "You really believed in this one, so of course it hurts more. How are you doing since you found out?",
                 ],
                 focusPoints: ["Don't make the decision for them", "Name the work they put in"]),

        Scenario(id: "failure-startup", category: .failure, difficulty: .hard,
                 title: "I shut the company down",
                 relationship: "A developer friend who once wanted to start up with you",
                 situation: "After two years, they've let four people go and sent investors a final email today.",
                 utterance: "I stood in front of the team and couldn't get the words out. I wasted two years of their lives.",
                 trap: "\"It was a great learning experience\" wraps the failure in a lesson and skips the feeling.",
                 modelAnswers: [
                    "Just standing there must have been brutal. Who's on your mind the most right now?",
                    "You cared about them, so of course it's heavy. I won't pretend to understand all of it, but I'll stay with you tonight.",
                 ],
                 focusPoints: ["Don't rush to call it experience", "Hear the guilt and the sadness separately"]),

        Scenario(id: "failure-promotion", category: .work, difficulty: .medium,
                 title: "They promoted someone I trained",
                 relationship: "A coworker who started when you did",
                 situation: "They've been passed over three years in a row. This time it went to someone two years newer.",
                 utterance: "If it was about skill, I could take it. I think people just don't see me.",
                 trap: "\"But you're great at your job\" is a compliment that also argues with what they just said.",
                 modelAnswers: [
                    "Feeling invisible, that hurts more than being told you're not ready. When did it start feeling that way?",
                    "Three years in a row, no wonder you're tired. Want to grab dinner after work, or would you rather be alone tonight?",
                 ],
                 focusPoints: ["Don't use praise to argue with a feeling", "Leave being alone as a real option"]),

        Scenario(id: "work-blamed", category: .work, difficulty: .medium,
                 title: "I got called out in front of everyone",
                 relationship: "A junior developer you mentor",
                 situation: "They were named as the cause of an outage in an all-hands meeting. Their code was part of it.",
                 utterance: "I know I messed up. But did they really have to say it in front of everyone?",
                 trap: "Because it's partly true, it's tempting to start teaching. That turns comfort into a second scolding.",
                 modelAnswers: [
                    "Making a mistake and being treated like that are two different things. That must have been humiliating. What was that like for you?",
                    "It must have felt like it all landed on you. Let's look at the code tomorrow. Tonight you don't have to think about it.",
                 ],
                 focusPoints: ["Keep the facts and the feeling apart", "Notice that now isn't the time for feedback"]),

        Scenario(id: "work-burnout", category: .work, difficulty: .hard,
                 title: "I don't hate my job. I feel nothing",
                 relationship: "A senior colleague of five years",
                 situation: "Their results are still good, but for months they haven't wanted to do anything.",
                 utterance: "It's not even that it's hard. I just don't feel anything. That's what scares me.",
                 trap: "\"Get some rest\" or \"Try working out\" is the last thing someone in this place wants to hear.",
                 modelAnswers: [
                    "Feeling nothing can be more frightening than feeling bad. That makes sense to me. When did it start?",
                    "I'm not going to offer fixes. That sounds scary, and I'm listening. Tell me more?",
                 ],
                 focusPoints: ["Don't prescribe habits", "If it lasts, suggest professional help, but listen first"]),

        Scenario(id: "relationship-breakup", category: .relationship, difficulty: .easy,
                 title: "We broke up after seven years",
                 relationship: "A close friend",
                 situation: "Their partner ended it. They still haven't sorted out the apartment the two of them shared.",
                 utterance: "All their stuff is still here. If I pack it up, it's really over, so I can't.",
                 trap: "\"You'll find someone better\" tries to replace the loss with the next person.",
                 modelAnswers: [
                    "Packing it up would make it real. That makes sense. There's no rush, it can all stay there.",
                    "After seven years, it must be everywhere you look. What's the hardest time of day?",
                 ],
                 focusPoints: ["Leave the next relationship out of it", "Don't hurry the packing"]),

        Scenario(id: "relationship-friend-fade", category: .relationship, difficulty: .medium,
                 title: "My best friend and I drifted apart",
                 relationship: "A friend from the neighborhood",
                 situation: "There was no fight. The messages just slowed down, and it's been a year.",
                 utterance: "We didn't even fight, so I don't know how it got like this. And reaching out first feels needy.",
                 trap: "\"Just text them\" is something they've already thought about dozens of times.",
                 modelAnswers: [
                    "Not knowing why must be the worst of it. When do you miss them? I'm listening.",
                    "It feels needy, so you hold back. I get why. What do you miss most about them?",
                 ],
                 focusPoints: ["Don't hand over the obvious fix", "Take pride seriously as a feeling"]),

        Scenario(id: "relationship-inlaw", category: .family, difficulty: .hard,
                 title: "The same question every holiday",
                 relationship: "Your spouse",
                 situation: "Your relatives asked about having kids again. You're driving home together.",
                 utterance: "Why am I always the one who has to hear it? You just sat there and said nothing.",
                 trap: "The moment you explain why you were quiet, it becomes a defense.",
                 modelAnswers: [
                    "I stayed quiet and left you alone with it. That must have hurt. I'm sorry.",
                    "I'm sorry I let you take that by yourself. Next time I'll speak up first. You're allowed to be angry with me.",
                 ],
                 focusPoints: ["Acknowledge the hurt before explaining yourself", "Don't defend, even when you're being blamed"]),

        Scenario(id: "family-parent-care", category: .family, difficulty: .hard,
                 title: "Six months of caring for Mom",
                 relationship: "Your older sister",
                 situation: "She's looking after your mother almost alone, because she's the only one who lives nearby.",
                 utterance: "Sometimes I wish it would just be over for her. What kind of person thinks that?",
                 trap: "If you deny the thought or look shocked, she'll never say it out loud again.",
                 modelAnswers: [
                    "Thinking that doesn't make you a bad person. You've carried this alone for six months.",
                    "That must have been hard to say out loud. Are you sleeping at all?",
                 ],
                 focusPoints: ["Don't flinch at a guilty confession", "Ask how the caregiver is doing"]),

        Scenario(id: "family-child-school", category: .family, difficulty: .medium,
                 title: "My kid is always alone at school",
                 relationship: "A fellow parent and friend",
                 situation: "They just found out their third grader spends every recess alone.",
                 utterance: "What did I do wrong? Maybe we shouldn't have moved when we did.",
                 trap: "\"Kids are like that\" makes a worried parent feel silly.",
                 modelAnswers: [
                    "It's not your fault, and I can see why you keep going over it. What worries you the most?",
                    "That must have kept you up at night. Want to get coffee today and tell me more?",
                 ],
                 focusPoints: ["Meet self-blame with acknowledgement", "Care for the parent before discussing the child"]),

        Scenario(id: "health-diagnosis", category: .health, difficulty: .hard,
                 title: "I'm waiting for test results",
                 relationship: "A friend of ten years",
                 situation: "They had a scan and have to wait a week. Nothing is confirmed yet.",
                 utterance: "Ten people have already told me it'll be fine. But every night I go to the worst place.",
                 trap: "They've just told you that \"it'll be fine\" has stopped working.",
                 modelAnswers: [
                    "I won't tell you it'll be fine. The waiting sounds awful, and that must be worse at night. How are you sleeping?",
                    "The nights must feel endless. Call me, even late. I'll pick up.",
                 ],
                 focusPoints: ["Don't repeat the line they've rejected", "Offer company instead of certainty"]),

        Scenario(id: "health-chronic", category: .health, difficulty: .medium,
                 title: "It isn't something that goes away",
                 relationship: "A friend you used to work out with",
                 situation: "They've been diagnosed with a chronic illness they'll manage for the rest of their life.",
                 utterance: "Everyone keeps telling me what to eat and what to try. I've heard it all from my doctor.",
                 trap: "One more health tip repeats exactly the mistake they're describing.",
                 modelAnswers: [
                    "That sounds tiring. No tips from me. How are you feeling these days?",
                    "All that advice must be exhausting. You don't have to be a patient with me. Want to go for a walk on Saturday?",
                 ],
                 focusPoints: ["Hold back the information", "Keep the friendship as it was"]),

        Scenario(id: "selfblame-mistake", category: .selfBlame, difficulty: .hard,
                 title: "I almost caused an accident",
                 relationship: "A younger colleague",
                 situation: "A moment of carelessness nearly ended badly. No one was hurt, but they can't let it go.",
                 utterance: "Everyone says thank goodness nobody got hurt. But my hands shake every time I think about it.",
                 trap: "\"But nobody got hurt\" is what everyone has said already, and it doesn't reach them.",
                 modelAnswers: [
                    "You can be relieved and still be scared. Both can be true. What part keeps coming back?",
                    "With everyone saying it's fine, that must have felt even lonelier. Tell me more, if you want to.",
                 ],
                 focusPoints: ["A good outcome doesn't cancel the fear", "Ask about the moment that keeps replaying"]),

        Scenario(id: "selfblame-hurt-someone", category: .selfBlame, difficulty: .medium,
                 title: "I said something that hurt a friend",
                 relationship: "A coworker",
                 situation: "A careless remark hurt someone they work with, and things have been cold since.",
                 utterance: "I apologized, but it's not the same. Maybe I'm just a terrible person.",
                 trap: "\"You're a good person\" argues with the self-blame and leaves the guilt untouched.",
                 modelAnswers: [
                    "Apologizing and still feeling that distance, that hurts. What was it like when you talked to them?",
                    "One careless sentence doesn't make you a terrible person. What's weighing on you most?",
                 ],
                 focusPoints: ["Don't rush to deny the self-blame", "Separate the apology from the guilt"]),

        Scenario(id: "vague-nothing", category: .vague, difficulty: .hard,
                 title: "There's no reason, and that's worse",
                 relationship: "An old friend",
                 situation: "They've been low for weeks. Nothing happened, and they don't know why either.",
                 utterance: "When people ask what's wrong, I've got nothing. Isn't it weirder to feel like this for no reason?",
                 trap: "A string of questions looking for the cause only leaves them more alone.",
                 modelAnswers: [
                    "You don't need a reason to feel low. Some stretches are just heavy.",
                    "You don't have to explain it to me. I'm here either way.",
                 ],
                 focusPoints: ["Don't dig for a cause", "Lift the pressure to explain"]),
    ]
}

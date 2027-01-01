import Foundation

/// English counterpart of `PhraseRules`.
///
/// Keywords are lowercase with apostrophes removed ("youre", "dont"), because
/// that is how `NormalizedText` prepares an English transcript. They match on
/// whole words only.
enum EnglishPhraseRules {

    static let literal: [PhrasePattern] = helpful + harmful

    static let proximity: [ProximityPattern] = [
        // "how lonely", "so unfair", "really scary": naming the feeling back.
        ProximityPattern(.validation, weight: 3, maxGap: 14,
                         stems: ["how", "so", "really", "such a"],
                         followers: [
                            "hard", "painful", "lonely", "unfair", "scary", "frightening", "exhausting",
                            "exhausted", "heavy", "heartbreaking", "frustrating", "humiliating", "awful",
                            "rough", "confusing", "tired", "hurt", "scared", "alone",
                         ]),
    ]

    private static let helpful: [PhrasePattern] = [
        PhrasePattern(.validation, weight: 3, [
            "makes sense", "of course you", "of course it", "no wonder", "anyone would",
            "i can see why", "i understand why", "i get why",
            "not your fault", "isnt your fault", "wasnt your fault",
            "doesnt make you", "youre not a bad", "youre allowed to",
            "its okay to", "its ok to", "you dont have to", "you dont need to", "you dont need a reason", "you dont owe",
            "theres no rush", "no rush", "take your time", "take all the time",
            "that sounds", "that must", "must have been", "must have felt", "must feel", "must be",
            "thats a lot", "thats hard", "thats awful", "thats exhausting", "that hurts", "i hear you",
        ]),
        PhrasePattern(.validation, weight: 2, ["im sorry", "im so sorry", "sounds like", "both can be true"]),
        PhrasePattern(.curiosity, weight: 2, [
            "whats the hardest", "what was the hardest", "whats been", "what happened",
            "tell me more", "tell me about", "want to tell me", "want to talk", "do you want to talk",
            "how are you feeling", "how are you doing", "how have you been", "how are you sleeping",
            "are you sleeping", "how did that", "how did it", "how long have", "what was that like",
            "what was it like", "whats it like", "whats going through", "when did", "when does",
            "what do you miss", "what are you most", "what worries", "whats weighing", "whos on your mind",
            "id like to hear", "im listening", "what would help", "what part", "which part", "what keeps",
        ]),
        PhrasePattern(.presence, weight: 3, [
            "im here", "ill be here", "here for you", "here with you", "not going anywhere",
            "ill come over", "can i come", "let me come", "ill stay", "stay with you", "sit with you",
            "be with you", "ill call", "call me", "text me", "ill bring", "bring you", "ill drive",
            "pick you up", "ill pick up", "grab coffee", "get coffee", "grab dinner", "get dinner",
            "grab a drink", "go for a walk", "come with you", "go with you", "ill check in",
            "ill handle", "ill take care", "hug", "thinking of you", "thinking about you",
            "ill just listen", "ill speak up",
        ]),
        PhrasePattern(.presence, weight: 1, [
            "tonight", "tomorrow", "this weekend", "after work", "this week", "on saturday", "on sunday",
        ]),
        PhrasePattern(.ownUncertainty, weight: 2, [
            "i dont know what to say", "dont have the right words", "dont know the right",
            "i cant imagine", "cant fully understand", "wont pretend to understand",
            "wish i knew what to say",
        ]),
    ]

    /// "I won't tell you it'll be okay" disowns the phrase rather than using it.
    private static let disowned = ["wont tell you", "wont say", "not going to tell you", "not going to say"]

    private static let harmful: [PhrasePattern] = [
        // The lines the cases themselves warn about. Every quoted trap must be caught (see TrapTests).
        PhrasePattern(.minimizing, weight: 2, rewrite: "It sounds like that keeps coming back to you", cancelIfPrecededBy: disowned, [
            "did everything you could", "did all you could", "did your best", "nobody got hurt", "no one got hurt",
            "youre a good person", "great at your job", "good at your job",
        ]),
        PhrasePattern(.minimizing, weight: 2, rewrite: "We don't have to talk about what's next", cancelIfPrecededBy: disowned, [
            "something else will come", "something will come along", "something better will", "learning experience",
            "good experience", "kids are like that", "all kids do", "kids will be kids",
        ]),
        PhrasePattern(.minimizing, weight: 2, rewrite: "Which moments are the hardest these days?", [
            "are you feeling better", "feeling better now", "are you better now", "are you okay now",
        ]),
        PhrasePattern(.advising, weight: 2, rewrite: "What worries you most right now?", [
            "fine to quit", "okay to quit", "get some rest", "try working out", "try exercising",
            "just text them", "just call them", "just reach out",
        ]),
        PhrasePattern(.advising, weight: 2, rewrite: "What worries you most right now?",
                      cancelIfPrecededBy: disowned + ["want to", "ready to"], ["try again"]),
        PhrasePattern(.minimizing, weight: 3, rewrite: "It makes sense that you're not okay right now",
                      cancelIfPrecededBy: disowned, [
            "itll be okay", "itll be ok", "itll be fine", "itll be alright", "it will be okay", "it will be fine",
            "youll be okay", "youll be fine", "youll be alright", "everything will be", "everythings going to be",
            "itll get better", "it gets better", "it will get better", "things will get better",
            "itll work out", "it will work out",
        ]),
        PhrasePattern(.minimizing, weight: 3, rewrite: "That sounds really hard", cancelIfPrecededBy: disowned, [
            "not a big deal", "no big deal", "not that bad", "not so bad", "could be worse",
            "could have been worse", "everyone goes through", "happens to everyone", "happens to the best",
            "just a dog", "just a job", "just a test",
        ]),
        PhrasePattern(.minimizing, weight: 2, rewrite: "However long this takes, I'm here", cancelIfPrecededBy: disowned, [
            "happens for a reason", "time heals", "blessing in disguise", "in a better place", "meant to be",
            "plenty of fish", "youll find someone", "find someone better", "something better",
            "this too shall pass", "youll laugh about",
        ]),
        PhrasePattern(.minimizing, weight: 2, rewrite: "You don't have to find the good in this", cancelIfPrecededBy: disowned, [
            "bright side", "stay positive", "think positive", "be positive", "be grateful", "be thankful",
            "at least", "have it worse", "silver lining",
        ]),
        PhrasePattern(.minimizing, weight: 1, rewrite: "What's the hardest part right now?", [
            "cheer up", "hang in there", "stay strong", "be strong", "chin up", "you got this", "youve got this",
        ]),
        PhrasePattern(.judging, weight: 3, rewrite: "How did it happen?", [
            "i told you", "told you so", "your fault", "why did you", "why didnt you", "why would you",
            "should have known", "you should have", "you shouldve", "what did you expect", "saw this coming",
            "you always", "you never",
        ]),
        PhrasePattern(.judging, weight: 3, rewrite: "It makes sense that you feel that way", [
            "overreacting", "too sensitive", "so sensitive", "so dramatic", "being dramatic", "overthinking",
            "get a grip", "pull yourself together", "snap out of it", "toughen up", "man up",
        ]),
        PhrasePattern(.advising, weight: 2, rewrite: "Do you want me to just listen, or think it through with you?", [
            "you should", "you need to", "you have to", "you ought to", "you just need", "have you tried",
            "if i were you", "why dont you", "best thing to do", "you could always", "start over", "my advice",
        ]),
        PhrasePattern(.advising, weight: 2, rewrite: "What worries you most right now?", [
            "get some exercise", "go to the gym", "take a vacation", "keep busy", "stay busy", "keep yourself busy",
            "distract yourself", "move on",
        ]),
        PhrasePattern(.hijacking, weight: 3, rewrite: "Tell me more about what it's like for you", [
            "happened to me", "when i was", "i went through", "ive been through", "i know exactly how",
            "reminds me of", "my friend had", "my friend went", "a friend of mine", "my cousin", "i had the same",
        ]),
        PhrasePattern(.shuttingDown, weight: 3, rewrite: "It's okay to cry", [
            "dont cry", "stop crying", "dont think about it", "stop thinking about", "dont worry",
            "forget about it", "let it go", "get over it", "calm down", "dont be sad", "dont be upset",
        ]),
    ]
}

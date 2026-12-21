import WhimsCore

/// Demo notes written for each whim, so every note in the prototype matches what the person did.
extension Seed {
    static let notesByWhim: [String: [String]] = [
        "text-someone-you-miss": [
            "Texted Dana for the first time since the move. We're getting dinner.",
            "Messaged my old roommate. She replied with a voice note within a minute.",
            "Texted Marcus. Turns out he was about to text me."
        ],
        "send-a-friend-a-photo-that-reminds-you-of-them": [
            "Sent Mira the dumpling place we found in college. Still open.",
            "A dog in a raincoat. Had to send it to Kai.",
            "Sent Marco a picture of the ugliest couch. He wants it."
        ],
        "tell-a-friend-one-specific-thing-you-admire-about-them": [
            "Told Ivy she makes every room calmer. She went quiet, then said thanks.",
            "Told Dev I admire how he asks for help. He did not expect that.",
            "Told my sister she's braver than me. She screenshotted it."
        ],
        "tell-someone-they-were-right-about-something": [
            "Told my brother he was right about the apartment.",
            "Admitted to Eli the shortcut was slower. He was gracious.",
            "Told my mom she was right about the coat. It's cold."
        ],
        "compliment-a-stranger": [
            "Told a woman on the train her scarf was perfect. She knitted it.",
            "Complimented a guy's handwriting at the post office. He blushed.",
            "Told the bus driver I liked his playlist."
        ],
        "say-good-morning-to-someone-you-pass": [
            "Said good morning to the crossing guard. She sang it back.",
            "Good morning to a runner. He waved without breaking stride.",
            "Said morning to my neighbor I've never spoken to. Her name is June."
        ],
        "bring-a-friend-a-snack-or-a-coffee": [
            "Brought Dev an oat latte at 9am. He looked at me like I'd saved his life.",
            "Left a coffee on Rosa's desk with a sticky note.",
            "Picked up two croissants on the way to Ivy's."
        ],
        "share-your-lunch-or-a-snack-with-someone": [
            "Split my sandwich with Eli. He returned the favor with fries.",
            "Shared clementines with the whole team.",
            "Gave half my lunch to a coworker who forgot hers."
        ],
        "walk-through-a-neighborhood-youve-never-explored": [
            "Walked through Ditmas Park. The houses are unreal.",
            "Found a tiny bakery three blocks from my usual route.",
            "Wandered around a neighborhood near work. There's a garden hidden back there."
        ],
        "take-a-different-route-home": [
            "Took the long way home and caught the sunset.",
            "Walked home by the river instead. Fifteen extra minutes, worth it.",
            "New route home. Found a record store."
        ],
        "thank-someone-for-something-they-did-months-ago": [
            "Thanked Kai for driving me to the airport in March. He forgot. I didn't.",
            "Thanked my old manager for taking a chance on me.",
            "Thanked Lena for the soup when I was sick. Months late, still meant it."
        ],
        "write-a-two-line-thank-you-note-and-hand-it-over": [
            "Wrote two lines for the front desk team. They pinned it up.",
            "Left a note for the mail carrier. Short and true.",
            "Handed my landlord a thank-you note. He laughed, then read it twice."
        ],
        "call-a-family-member-just-to-chat": [
            "Called Grandma just to talk. Forty minutes, no agenda.",
            "Called my dad on my walk. We talked about baseball and nothing.",
            "Called my aunt. She told me a story about my mom I'd never heard."
        ],
        "send-a-voice-memo-to-a-friend-instead-of-a-text": [
            "Voice memo to Eli instead of a text. He sent one back.",
            "Sent Rosa a voice memo from the park. Birds included.",
            "Recorded a long voice memo for Marco. He said it felt like a podcast."
        ],
        "eat-lunch-somewhere-new": [
            "Tried the Ethiopian place on 9th. Lunch was incredible.",
            "Ate lunch on a bench by the library. New favorite spot.",
            "Got tacos from the truck I always walk past."
        ],
        "order-something-youve-never-tried": [
            "Ordered the black sesame latte. Weird and great.",
            "Got the special without asking what it was. No regrets.",
            "Tried jackfruit for the first time."
        ],
        "ask-a-stranger-for-a-recommendation": [
            "Asked the guy next to me what he was reading. Bought it after.",
            "Asked a woman at the market which peaches to get. She picked three for me.",
            "Asked a local for the best pizza nearby. She was right."
        ],
        "ask-a-barista-or-cashier-how-their-day-is-going": [
            "Asked the barista how her day was going. She said nobody asks.",
            "Asked the cashier about his day. It's his birthday.",
            "Asked the barista how it was going. We talked about her band."
        ],
        "lend-someone-a-book-you-love": [
            "Lent Ivy my copy of Pachinko. She's already on chapter four.",
            "Gave Dev the book that got me through last winter.",
            "Lent my favorite cookbook to my neighbor."
        ],
        "recommend-a-show-or-podcast-to-a-friend": [
            "Told Kai to watch Slow Horses. He started it last night.",
            "Sent Lena my favorite podcast episode. She loved it.",
            "Recommended a show to my dad. Now he texts me about it."
        ],
        "compliment-someones-dog-to-its-owner": [
            "Met Bean, a very patient puppy. Told his owner he was perfect.",
            "Told a man his corgi had great posture. He agreed.",
            "Complimented a greyhound in a sweater. The owner beamed."
        ],
        "ask-someone-their-dogs-name": [
            "Asked a woman her dog's name. Pancake.",
            "The dog's name is Walter. He is ten and very calm.",
            "Asked about a puppy on the subway. Her name is Olive."
        ],
        "take-a-15-minute-walk-with-no-headphones": [
            "Walked without headphones. Heard so many birds.",
            "Fifteen minutes, no headphones. My head is so much quieter.",
            "Walked around the block with nothing in my ears. Noticed a mural I'd missed."
        ],
        "sit-outside-for-ten-minutes-and-look-around": [
            "Sat on the stoop for ten minutes. Two neighbors said hi.",
            "Ten minutes in the park. Watched a kid teach his dad to skate.",
            "Sat outside with my tea. The light was perfect."
        ],
        "ask-an-old-friend-how-theyre-really-doing": [
            "Asked Marco how he's really doing. We talked for an hour.",
            "Checked in on Mira. She's been having a hard month.",
            "Asked an old friend how she was, and meant it. She said thank you for asking twice."
        ],
        "reply-to-a-message-youve-been-putting-off": [
            "Finally replied to Ivy's message from October. She was so nice about it.",
            "Answered the email I'd been dreading. It took five minutes.",
            "Replied to my cousin. We're meeting up next month."
        ],
        "teach-someone-something-youre-good-at": [
            "Taught Eli how to make pour-over. He's hooked.",
            "Showed my coworker a spreadsheet trick. She gasped.",
            "Taught my niece to whistle. Partly."
        ],
        "share-a-tip-that-saves-you-time": [
            "Shared my meal-prep trick with the team.",
            "Told Kai about the keyboard shortcut. He uses it all day now.",
            "Showed my roommate how to fold fitted sheets."
        ],
        "tell-a-family-member-something-you-learned-from-them": [
            "Told my dad I still use his way of packing a car.",
            "Told my grandma I make her rice every week.",
            "Told my mom I learned patience from her. She cried a little."
        ],
        "tell-someone-their-advice-helped-you": [
            "Told Rosa her advice about my interview worked.",
            "Told my mentor her advice changed how I run meetings.",
            "Told Dev I took his advice and it went great."
        ],
        "visit-a-local-shop-you-always-walk-past": [
            "Finally went into the plant shop on the corner. Left with a fern.",
            "Went into the tiny bookstore I always pass. The owner gave me a bookmark.",
            "Visited the hardware store. The owner knew everything."
        ],
        "browse-a-shelf-at-a-bookstore-or-library-youd-normally-skip": [
            "Browsed the poetry shelf. Found one I love.",
            "Picked a book from the gardening section. Who am I now.",
            "Spent twenty minutes in history. Checked out two."
        ],
        "bring-flowers-to-a-friend": [
            "Brought Lena peonies for no reason.",
            "Flowers for Ivy after her long week.",
            "Took tulips to my neighbor. She put them in the window."
        ],
        "pick-up-a-small-thing-for-someone-on-your-way": [
            "Picked up the good gum Kai likes.",
            "Grabbed my roommate's favorite cookies on the way home.",
            "Got Rosa a postcard from the museum."
        ],
        "tell-a-coworker-or-classmate-they-did-great-work": [
            "Told Jo her deck was the clearest one all quarter.",
            "Told a classmate his presentation was the best one.",
            "Told the new designer her work made the launch."
        ],
        "give-someone-credit-in-front-of-others": [
            "Gave Marco credit in standup. He looked surprised.",
            "Said it was Lena's idea in the meeting. Because it was.",
            "Thanked Eli in front of the whole team."
        ],
        "invite-someone-to-get-coffee-this-week": [
            "Asked the new person on my team to coffee. Thursday.",
            "Invited Dev for coffee. We're going Friday.",
            "Coffee with my neighbor on Saturday. First time."
        ],
        "make-a-plan-with-a-friend-you-keep-meaning-to-see": [
            "Finally booked dinner with Mira. It's on the calendar.",
            "Made a real plan with Kai. Saturday hike.",
            "Locked in brunch with Ivy after three months of maybe."
        ],
        "start-a-conversation-with-someone-in-line": [
            "Chatted with a woman in line about her kid's science project.",
            "Talked to the guy behind me about the Knicks. Ten minutes flew.",
            "Asked someone in line what she was getting. Now I have a new order."
        ],
        "thank-someone-whose-work-usually-goes-unnoticed": [
            "Thanked the night janitor at work. His name is Ray.",
            "Thanked the person who restocks the office kitchen.",
            "Thanked our building's super. He said nobody does."
        ],
        "offer-to-help-someone-with-a-chore": [
            "Helped my neighbor carry groceries up four floors.",
            "Helped Ivy move a bookshelf. It took two hours and pizza.",
            "Offered to help my mom clean the garage."
        ],
        "do-one-chore-that-someone-else-usually-does": [
            "Did the dishes before my roommate got home.",
            "Took out the recycling. It's usually Eli's job.",
            "Folded my partner's laundry."
        ],
        "learn-the-name-of-someone-you-see-often-but-never-talk-to": [
            "The guy at the bodega is named Sal. Finally asked.",
            "Learned the name of the woman I see on my run. Denise.",
            "Asked the security guard his name. It's Marcus."
        ],
        "hold-a-door-and-say-something-kind": [
            "Held the door for a man with a stroller and said his kid was cute.",
            "Held the door and told someone I liked her jacket.",
            "Held the door at the pharmacy. We both said have a good one."
        ],
        "text-a-former-teacher-or-mentor-to-say-thanks": [
            "Emailed my high school English teacher. She remembered me.",
            "Thanked my first boss. He wrote back a whole paragraph.",
            "Texted my old coach. He sent a thumbs up and a long message."
        ],
        "check-in-on-a-coworker-or-classmate-whos-been-quiet": [
            "Checked in on a coworker who's been quiet. Her dad is sick.",
            "Asked a classmate how he was doing. He seemed relieved.",
            "Messaged a teammate. She said it helped to be asked."
        ],
        "find-the-best-spot-in-a-nearby-park": [
            "Found the best bench in the park. Under the big oak.",
            "Found a quiet spot by the pond. Going back tomorrow.",
            "Best spot: the hill with the skyline view."
        ],
        "watch-the-sunset-from-somewhere-outside": [
            "Watched the sunset from the roof. Pink everywhere.",
            "Caught the sunset on my walk. Had to stop.",
            "Sunset from the pier. Ten minutes, no phone."
        ],
        "tell-a-friend-why-youre-glad-you-met": [
            "Told Kai I'm glad we met at that terrible party.",
            "Told Lena I'm glad she sat next to me in orientation.",
            "Told Marco why I'm glad we're friends. He called me right away."
        ],
        "tell-someone-what-you-like-about-their-style": [
            "Told my coworker I love her rings.",
            "Told a stranger his jacket was great. Vintage, he said.",
            "Told Ivy her style always looks effortless."
        ],
        "send-a-friend-a-song-that-made-you-think-of-them": [
            "Sent Rosa the song from our road trip.",
            "Sent Dev a song he'd hate. He loved it.",
            "Sent Mira a song. She added it to her playlist."
        ],
        "wish-someone-luck-on-something-coming-up-for-them": [
            "Wished Eli luck on his exam. He passed.",
            "Texted Ivy good luck before her interview.",
            "Told my coworker good luck on her presentation."
        ],
        "invite-someone-on-a-short-walk": [
            "Walked with my neighbor after dinner. We do this now.",
            "Asked a coworker for a walk at lunch. Best meeting of the week.",
            "Took my mom on a walk around her block."
        ],
        "take-a-photo-of-something-beautiful-on-your-way": [
            "The light on the bridge this morning.",
            "Sun through the trees on my street.",
            "Found the prettiest door on my way to work."
        ],
        "send-a-photo-from-a-good-memory-to-the-people-in-it": [
            "Sent the group chat our camping photo from 2019. Chaos followed.",
            "Sent my family a photo from the beach trip.",
            "Sent Kai our graduation photo. He's framing it."
        ],
        "give-something-you-dont-use-to-someone-who-will": [
            "Gave my old bike to a coworker's kid.",
            "Gave Ivy my spare monitor.",
            "Donated the coat I never wear to a friend who needed one."
        ],
        "tell-someone-youre-proud-of-them": [
            "Told my sister I'm proud of her. She went quiet.",
            "Told Dev I'm proud of how he handled it.",
            "Told my cousin I'm proud of her new job."
        ],
        "tell-someone-youre-glad-theyre-in-your-life": [
            "Told my best friend I'm glad she's in my life. She said same.",
            "Told my partner I'm glad they're here.",
            "Told Rosa I'm lucky to have her."
        ],
        "ask-someone-where-they-got-something-you-like": [
            "Asked a woman where she got her tote. A market in Queens.",
            "Asked about a guy's sneakers. He was so happy someone noticed.",
            "Asked where someone got their plant. Now I have one too."
        ],
        "leave-a-kind-note-somewhere-for-a-stranger-to-find": [
            "Left a note in a library book. 'You're doing great.'",
            "Stuck a kind note on the laundromat board.",
            "Left a note on a café table. Hope someone needed it."
        ]
    ]

    /// Photos that fit each whim; whims without one get a line and a feeling only.
    /// For whims without a photo of their own: everyday pictures that fit any whim of the kind.
    static let photoByKind: [Kind: [String]] = [
        .reachOut: ["n_coffee2", "n_picnic", "n_sunset"],
        .sayIt: ["n_thanks", "n_flowers", "n_thanks2"],
        .stranger: ["n_coffee", "n_street", "n_sandwich"],
        .share: ["n_flowers2", "n_sandwich", "n_books"],
        .wander: ["n_street", "n_sunset", "n_picnic"]
    ]

    static let photoByWhim: [String: [String]] = [
        "bring-a-friend-a-snack-or-a-coffee": ["n_coffee", "n_coffee4", "n_coffee3"],
        "invite-someone-to-get-coffee-this-week": ["n_coffee2", "n_coffee3", "n_coffee4", "n_coffee"],
        "ask-a-barista-or-cashier-how-their-day-is-going": ["n_coffee4", "n_coffee"],
        "make-a-plan-with-a-friend-you-keep-meaning-to-see": ["n_coffee2", "n_coffee3"],
        "bring-flowers-to-a-friend": ["n_flowers", "n_flowers2"], "pick-up-a-small-thing-for-someone-on-your-way": ["n_flowers2"],
        "take-a-photo-of-something-beautiful-on-your-way": ["n_sunset", "n_street"],
        "share-your-lunch-or-a-snack-with-someone": ["n_sandwich", "n_picnic"], "eat-lunch-somewhere-new": ["n_sandwich"],
        "order-something-youve-never-tried": ["n_coffee3", "n_coffee"], "find-the-best-spot-in-a-nearby-park": ["n_picnic"],
        "take-a-different-route-home": ["n_street", "n_sunset"], "walk-through-a-neighborhood-youve-never-explored": ["n_street"],
        "watch-the-sunset-from-somewhere-outside": ["n_sunset", "n_street"], "sit-outside-for-ten-minutes-and-look-around": ["n_sunset"],
        "write-a-two-line-thank-you-note-and-hand-it-over": ["n_thanks", "n_thanks2"],
        "leave-a-kind-note-somewhere-for-a-stranger-to-find": ["n_thanks2"],
        "thank-someone-for-something-they-did-months-ago": ["n_thanks2"], "text-a-former-teacher-or-mentor-to-say-thanks": ["n_thanks"],
        "lend-someone-a-book-you-love": ["n_books"], "browse-a-shelf-at-a-bookstore-or-library-youd-normally-skip": ["n_books"],
        "visit-a-local-shop-you-always-walk-past": ["n_books"],
        "compliment-someones-dog-to-its-owner": ["p237", "p1025", "p837"], "ask-someone-their-dogs-name": ["p1062", "p237"]
    ]
}

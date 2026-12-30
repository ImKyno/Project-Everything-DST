local _G      = GLOBAL
local STRINGS = _G.STRINGS

STRINGS.WAGSTAFF_RADIO =
{
    TIME =
    {
        DAY = "day",
        DAYS = "days",
        MINUTE = "minute",
        MINUTES = "minutes",
        SECOND = "second",
        SECONDS = "seconds",
    },

    HOUNDED =
    {
        NAME = "Threat Alert",

        QUOTES =
        {
            INTRO =
            {
                "This is your scheduled threat bulletin!",
                "Attention, listeners. We interrupt your silence with a matter of some importance!",
                "You are tuned to the Vox Emergency Broadcast. Incoming threat report!",
                "Good day, survivors. Your local threat forecast is now being updated!",
                "Attention. Hostile activity has been detected somewhere in the vicinity!",
            },

            STATUS =
            {
                ATTACKING =
                {
                    "Hostile activity is currently underway!",
                    "This is an active threat situation! Hostile activity is currently in progress!",
                },

                IMMINENT =
                {
                    "Hostile activity is imminent! I repeat, hostile creatures are approaching!",
                    "Warning! An attack is imminent! Prepare yourselves accordingly!",
                    "Incoming threat detected! Hostile activity is expected shortly!",
                    "This is not a drill! Hostile activity is imminent!",
                },

                NEXT =
                {
                    "Our instruments indicate the next hostile attack will occur in %s.",
                    "Current readings place the next hostile attack in approximately %s.",
                    "The next hostile incursion is expected in %s.",
                    "According to our latest calculations, hostile activity should begin in %s.",
                },

                FAIL =
                {
                    "No hostile activity is currently scheduled.",
                    "Our instruments report no incoming hostile activity.",
                },
            },

            OUTRO =
            {
                "That concludes this emergency transmission. Stay alert.",
                "You have been listening to the Vox Emergency Broadcast. Good luck out there.",
                "This concludes the current threat bulletin. Try not to become part of the statistics.",
                "End of transmission. Stay vigilant!",
                "That concludes our report. Keep your weapons close and your eyes open.",
            },
        },
    },

    WEATHER =
    {
        NAME = "Weather Forecast",

        QUOTES =
        {
            INTRO =
            {
                "Welcome to VOX 5... your number one source for weather news.",
                "This is your latest weather update.",
                "You're tuned in to the weather report.",
                "You're listening to the weather forecast!",
                "Here's the latest news from the skies above.",
            },

            STATUS =
            {
                HAPPENING =
                {
                    RAIN =
                    {
                        "The skies have opened up. Rain is falling now!",
                        "Clouds have gathered, and the rain has arrived!",
                        "A steady rain is falling across the area!",
                        "The clouds are pouring today!",
                    },

                    ACIDRAIN =
                    {
                        "The skies are turning hostile! Acid rain is falling!",
                        "A dangerous shower is underway! Acid rain is falling!",
                        "The clouds are leaking something much less pleasant!",
                        "Acid rain has arrived! Keep away from the drops!",
                    },

                    SNOW =
                    {
                        "The temperature has dropped. Snow is falling.",
                        "Looks like a snowstorm is happening right now.",
                        "Winter has arrived early. Snow is falling now.",
                        "A cold front has settled in. Snow is falling.",
                    },
                },

                NEXT =
                {
                    RAIN =
                    {
                        "Clouds are gathering. Rain is expected in %s!",
                        "The skies are darkening. Rain arrives in %s!",
                        "Looks like a storm is approaching in %s!",
                        "Rain is on the horizon, arriving in %s!",
                    },

                    ACIDRAIN =
                    {
                        "Something nasty is brewing overhead. Acid rain in %s!",
                        "The clouds are turning sour. Acid rain arrives in %s!",
                        "A dangerous shower is approaching in %s!",
                        "The skies are preparing something unpleasant in %s!",
                    },

                    SNOW =
                    {
                        "A cold front is approaching. Snow arrives in %s!",
                        "The temperature is falling. Snow is expected in %s!",
                        "Winter is knocking. Snow arrives in %s!",
                        "We are about to face a snowstorm in approximately %s!",
                    },
                },

                FAIL =
                {
                    "The skies are quiet for now. No changes are expected.",
                    "Nothing unusual on the horizon.",
                    "The forecast is unclear. Keep watching the skies.",
                    "Our readings show no significant weather ahead.",
                },
            },

            OUTRO =
            {
                "That's the latest weather report. Keep an eye on the skies.",
                "That's all for now. Stay dry, or don't.",
                "Forecast complete. Watch the skies.",
                "Until next time, stay prepared for whatever falls.",
                "This was VOX 5 with your today's weather report.",
            },
        },
    },

    MOONPHASE =
    {
        NAME = "Lunar Cycle",

        QUOTES =
        {
            INTRO =
            {
                "The night is clear, and the moon has a story to tell.",
                "Look to the night sky. Here's what the moon has in store.",
                "Another night, another turn of the lunar cycle.",
                "The moon is on the air. Let's see what's next.",
                "Above us, the lunar cycle continues. Here's tonight's reading.",
            },

            STATUS =
            {
                NEXT =
                {
                    FULL =
                    {
                        "The moon is growing brighter. Full moon in %s.",
                        "A bright night is approaching. Full moon in %s.",
                        "The full moon is on its way, arriving in %s.",
                        "Moonlight will soon fill the night. Full moon in %s.",
                    },

                    NEW =
                    {
                        "The moon is fading into darkness. New moon in %s.",
                        "A darker sky is approaching. New moon in %s.",
                        "The moon will soon disappear from sight. New moon in %s.",
                        "The night will soon belong to the darkness. New moon in %s.",
                    },
                },

                FAIL =
                {
                    "The lunar readings are unclear tonight.",
                    "Our lunar instruments are unable to provide a forecast.",
                    "The moon's cycle cannot be determined at this time.",
                    "No reliable lunar reading is available.",
                },
            },

            OUTRO =
            {
                "The moon will keep its course. Until we meet beneath it again.",
                "That's all for tonight. Let the moonlight guide you.",
                "The night goes on, and so does the moon.",
                "Until the next phase, keep one eye on the sky.",
                "And so the lunar cycle continues. Good night.",
            },
        },
    },

    ANTLION =
    {
        NAME = "Seismic Activity",

        QUOTES =
        {
            INTRO =
            {
                "You're listening to the Wvulf's Seismic Watch.",
                "Welcome to the seismic broadcast!",
                "You're tuned in to the seismic report.",
                "This is your latest seismic update.",
                "This is the latest from beneath the surface.",
            },

            STATUS =
            {
                HAPPENING =
                {
                    "This is an active seismic event! Significant geological disturbance is occurring right now!",
                    "Seismic event confirmed. The surrounding terrain is currently unstable!",
                    "We're reading strong vibrations beneath the surface. This is happening now!",
                    "The earth is shifting beneath you. Seek stable ground immediately!",
                    "Heavy tremors detected! Whatever you're standing on, it may not stay still for long!",
                },

                IMMINENT =
                {
                    "The readings are rising. A seismic event is expected shortly!",
                    "Underground pressure is building. Tremors may begin at any moment!",
                    "Something is moving beneath the surface. Prepare for ground instability!",
                    "Seismic readings have reached a critical level. Brace yourself!",
                    "The instruments are picking up an approaching disturbance. Stay alert!",
                },

                NEXT =
                {
                    "Current readings indicate the next seismic event in %s.",
                    "The instruments predict another disturbance in %s.",
                    "Our measurements place the next seismic event approximately %s from now.",
                    "According to our latest calculations, seismic activity should begin in %s.",
                    "The seismic pattern suggests another tremor will occur in %s.",
                },

                FAIL =
                {
                    "The seismic readings have become too erratic to make a reliable prediction.",
                    "The current seismic readings are inconclusive. Further observation is required.",
                    "Our instruments can't establish a clear pattern in the underground activity.",
                    "Seismic data is currently insufficient for a meaningful forecast.",
                    "No reliable estimate can be made from the current seismic data.",
                },
            },

            OUTRO =
            {
                "End of transmission. Keep your footing!",
                "Transmission complete. Stay alert for further ground movement.",
                "That's all for now. Keep an eye on the ground beneath you.",
                "End of report. Whatever happens next, try not to be underneath it.",
                "That's the latest reading. If the ground starts moving, don't argue with it.",
            },
        },
    },

    WORLDLUCK =
    {
        NAME = "Fortune Teller",

        QUOTES =
        {
            INTRO =
            {
                "Ah... I sense that a new listener has joined us. A person from... *static*? Welcome, welcome!",
                "Ah... yes, I can hear the spirits whispering something to me.",
                "Welcome back to Waverly's Oracle! If you seek hidden knowledge of the future, well you've come to the right place.",
                "Welcome to Waverly's Oracle... the ONLY place where the voice of the spirits is channeled directly to YOU.",
                "Hoo.. I see a glimmer within my scrying orb... A shard of knowledge from the future!",
            },

            STATUS =
            {
                VERY_UNLUCKY =
                {
                    "The spirits are very displeased today. They will do their best to make your life difficult.",
                    "I sense a terrible disturbance in the threads of fate. Today, fortune is not your friend.",
                    "Hoo... such dreadful omens! Fortune appears to have abandoned you entirely.",
                    "Beware, dear listener. The wheel of fortune has turned sharply against you.",
                },

                UNLUCKY =
                {
                    "The spirits are somewhat annoyed today. Luck will not be on your side.",
                    "The spirits are somewhat mildly perturbed today. Luck will not be on your side.",
                    "The signs are unfavorable today. You may find fortune a little harder to come by.",
                    "I sense a slight chill in the threads of fate. Be wary of bad turns.",
                },

                NEUTRAL =
                {
                    "The spirits feel neutral today. The day is in your hands.",
                    "This is rare. The spirits feel absolutely neutral today.",
                    "The spirits offer neither blessing nor curse today. Your choices shall decide your fortune.",
                    "The scales of fortune are perfectly balanced. What a peculiar day.",
                },

                LUCKY =
                {
                    "The spirits are in good humor today. I think you'll have a little extra luck.",
                    "Ah... the winds of fortune are blowing in your favor today.",
                    "Hoo... what a lovely reading! The wheel of fortune turns gently in your favor.",
                    "A fortunate day lies ahead! Keep your eyes open for unexpected blessings.",
                },

                VERY_LUCKY =
                {
                    "The spirits are very happy today! They will do their best to shower everyone with good fortune.",
                    "Oh my! The threads of fate are positively glowing! Fortune is smiling upon you today.",
                    "The wheel of fortune spins wildly in your favor! Today may be a most extraordinary day.",
                    "Hoo! What a magnificent reading! Fortune herself seems to be watching over you.",
                },
            },

            OUTRO =
            {
                "You have been listening to the Waverly's Oracle daily fortune report. Good luck out there.",
                "This concludes the current luck assessment. Fortune favors the prepared.",
                "And that concludes today's reading. May the spirits guide your path.",
                "Our reading comes to an end. Until tomorrow, may fate be kind to you.",
                "That is all for today's prophecy. Good luck out there in the... *static*",
            },
        },
    },

    RIFT =
    {
        NAME = "Anomalous Frequency",

        QUOTES =
        {
            INTRO =
            {
                "Welcome to Anomaly Radio! Let's see what the instruments picked up today.",
                "You're listening to Anomaly Radio! Time to check today's readings.",
                "Welcome back to Anomaly Radio! Let's see if anything strange is out there.",
                "This is Anomaly Radio! Let's find out if the signal is back today.",
                "Welcome to Anomaly Radio! The equipment is ready, so let's check the readings.",
            },

            STATUS =
            {
                HAPPENING =
                {
                    "We've got one! Anomaly confirmed! It's happening!",
                    "It's here! The anomaly is active!",
                    "There it is! We've got an active anomaly!",
                    "The signal is live! Anomaly confirmed!",
                    "The anomaly should be happening right now!",
                    "The instruments are going wild! It's happening! it's happening!",
                },

                IMMINENT =
                {
                    "The signal is getting stronger. An anomaly may appear soon!",
                    "Something is approaching the frequency threshold!",
                    "The readings are rising. An anomalous event may be imminent!",
                    "The interference is intensifying. Something may be coming through!",
                },

                NEXT =
                {
                    "The next anomalous event is expected in %s!",
                    "Another signal anomaly is predicted in %s!",
                    "Our readings indicate unusual activity in %s!",
                    "The frequency is expected to return in %s!",
                    "Another disturbance should occur in %s!",
                },

                FAIL =
                {
                    "The signal is too unstable to make a reliable prediction!",
                    "Our instruments can't establish a pattern in the anomaly!",
                    "The frequency has become impossible to track!",
                    "No reliable data can be extracted from the current signal!",
                    "The readings are inconclusive. Whatever this is, it isn't behaving normally!",
                },
            },

            OUTRO =
            {
                "That's all from Anomaly Radio! Keep monitoring the frequencies...",
                "This has been Anomaly Radio! Keep your eyes on the strange stuff!",
                "Anomaly Radio signing off! We'll keep monitoring the signal!",
                "That's it for Anomaly Radio! Back to the lab!",
                "You've been listening to Anomaly Radio! Until the next strange signal!",
            },
        },
    },

    MUSIC =
    {
        NAME = "Music Station",

        QUOTES =
        {
            INTRO =
            {
                "Now playing: %s",
                "Now playing: %s, enjoy the music!",
                "You are listening to: %s",
                "It's time for some classics! Now playing: %s",
                "Today's melody is: %s",
            },
        },

        TRACKS =
        {
            NAMES =
            {
                THEME_DS = "Main Theme - Classic",
                THEME_SW = "Main Theme - Shipwrecked",
                THEME_HAM = "Main Theme - Hamlet",

                -- DST Songs.
                AUTUMN = "Work To Be Done",
                WINTER = "Working Through Winter",
                SPRING = "Spring Cleaning",
                SUMMER = "Summer Jobs",
                CAVE = "Cave Work",

                -- SW Songs.
                MILD = "Working On Island Time",
                WET = "Work It Like A Hurricane",
                GREEN = "Working In The Rain",
                DRY = "Working The Heat",
                ISLAND = "Sailing The Seas Of DS",

                -- HAM Songs.
                TEMPERATE1 = "Temperate Work",
                TEMPERATE2 = "Temperate Work - Classic",
                HUMID = "Humid Work",
                LUSH = "Lush Work",
                PORKLAND = "Entering The City",

                -- Misc Songs.
                RANDOM1 = "D.R. Style",
                RANDOM2 = "Creepy Forest",
                RANDOM3 = "Hoedown",
            },
        },
    },

    VOLCANO =
    {
        NAME = "Volcanic Activity",

        QUOTES =
        {
            INTRO =
            {
                "Welcome to Magma Watch! Let's check the latest readings from the volcano.",
                "You're listening to The Magma Watch! Time to see what the instruments have detected.",
                "Welcome back to Magma Watch! Let's find out how restless the mountain is today.",
                "This is Magma Watch! Let's take a look at the volcano's latest behavior.",
                "Welcome to Magma Watch! The instruments are ready. Let's check for signs of an eruption.",
            },

            STATUS =
            {
                HAPPENING =
                {
                    "We've got an eruption! The volcano is active!",
                    "It's happening! The mountain is spewing lava!",
                    "There it is! A full-scale volcanic eruption!",
                    "The readings are off the charts! The volcano has erupted!",
                    "Magma, ash, and fire! The eruption is underway!",
                },

                IMMINENT =
                {
                    "The pressure is rising! An eruption may be imminent!",
                    "The volcano is rumbling. Something is about to happen!",
                    "Magma activity is increasing. An eruption could be near!",
                    "The readings are becoming unstable. Prepare for an eruption!",
                },

                NEXT =
                {
                    "The next volcanic eruption is expected in %s!",
                    "Our readings predict another eruption in %s!",
                    "The volcano is expected to erupt again in %s!",
                    "The next period of volcanic activity is predicted in %s!",
                },

                FAIL =
                {
                    "The readings are too unstable to predict the next eruption!",
                    "Our instruments can't determine the volcano's activity cycle!",
                    "The seismic readings are inconclusive. No reliable prediction can be made!",
                    "The instruments aren't picking up a consistent pattern. Proceed with caution!",
                },
            },

            OUTRO =
            {
                "That's all for Magma Watch! Keep an eye on the mountain...",
                "This has been Magma Watch! Stay clear of any suspicious rumbling!",
                "You've been listening to Magma Watch! Until our next broadcast.",
                "That's it for Magma Watch! Back to the instruments.",
                "This concludes Magma Watch! Stay safe out there!",
            },
        },
    },

    APORKALYPSE =
    {
        NAME = "Omen Frequency",

        QUOTES =
        {
            INTRO =
            {
                "Welcome to Plateau Observatory! Let's see what the instruments have picked up today.",
                "You're listening to Plateau Observatory! Time to check the latest readings.",
                "Welcome back to Plateau Observatory! Let's see if the old signs have returned.",
                "This is Plateau Observatory! Let's find out if the signal is back today.",
                "Welcome to Plateau Observatory! The equipment is ready. Let's check the readings.",
            },

            STATUS =
            {
                HAPPENING =
                {
                    "We've got one! The disturbance is confirmed! It's happening!",
                    "It's here! The Aporkalypse is underway!",
                    "There it is! The disturbance is in full swing!",
                    "The readings are spiking! The Aporkalypse has begun!",
                    "The signs are unmistakable! It's happening right now!",
                    "The instruments are going wild! It's happening! It's happening!",
                },

                IMMINENT =
                {
                    "The readings are rising. The Aporkalypse may be near!",
                    "Something is stirring on the Plateau. The event may be imminent!",
                    "The disturbance is growing stronger. Something is approaching!",
                    "The instruments are detecting unusual activity. Prepare for the worst!",
                },

                NEXT =
                {
                    "The next disturbance is expected in %s!",
                    "Another disturbance is predicted in %s!",
                    "Our readings indicate unusual activity in %s!",
                    "The disturbance is expected to return in %s!",
                    "The next period of anomalous activity is predicted in %s!",
                },

                FAIL =
                {
                    "The readings are too erratic to make a reliable prediction!",
                    "Our instruments can't establish a pattern in the disturbance!",
                    "The signal is too unstable to determine when it will return!",
                    "No reliable data can be extracted from the current readings!",
                    "The results are inconclusive. Whatever is happening, it defies our instruments!",
                },
            },

            OUTRO =
            {
                "That's all from Plateau Observatory! Keep monitoring the readings...",
                "This has been Plateau Observatory! Stay alert for further developments.",
                "Plateau Observatory signing off! We'll keep monitoring the activity.",
                "That's it for Plateau Observatory! Back to the lab.",
                "You've been listening to Plateau Observatory! Until the next strange occurrence!",
            },
        },
    },
}

STRINGS.VAULT_DAGGER =
{
    EQUIPPED =
    {
        "Point me at something worth stabbing!",
        "Finally, I was getting bored.",
        "Are we going to murder something?",
        "Spare me the greetings, let's kill something!",
        "Ah, so YOU are the one they talk about.",
        "I have been waiting for this for sooo long!",
        "YOU and me, we are going to make a lot of things!",
    },

    UNEQUIPPED =
    {
        "Already done?",
        "Put me back to work!",
        "This ain't over yet, grinder!",
        "YOU will come back. Eventually.",
        "Put me back into my misery.",
        "Aren't we friends?",
        "I don't like what YOU are doing.",
    },

    MULTITHRUST =
    {
        "I AM RELENTLESS!",
        "I WILL PIERCE YOU THROUGH!",
        "HAVE AT THEM!",
        "CUT THROUGH LIES!",
        "IMPURE FOOLS!",
        "THEY DON'T STAND A CHANCE!",
        "YOU'RE NOTHING!",
    },

    THROWN =
    {
        "MAKE WAY!",
        "INCOMIIING!",
        "THIS IS WHAT I LIVE FOR!",
        "YOU CAN'T OUTRUN ME!",
        "TIME FOR RECKONING!",
        "GOTCHA!",
        "THWACK!",
    },

    RETURNED =
    {
        "Back to YOU. For now.",
        "YOU caught me. Disappointing.",
        "What happens if YOU miss?",
        "I am bounded to YOU.",
        "YOU can't run from me.",
        "I am back.",
        "Did YOU miss me?",
    },

    DROPPED =
    {
        "Hey! Don't leave me down here!",
        "What are YOU DOING? Come back!",
        "Pick me up! NOW! I demand!",
        "Fiiine, I will behave, probably.",
        "WHAT?! That wasn't the plan!",
        "Who chucks a talking weapon?!",
        "Are YOU going to leave me here?!",
    },

    IN_CONTAINER =
    {
        "YOU can't keep me cooped up in here!",
        "Let me out! I have stabbing to do!",
        "YOU can't just leave me in here!",
        "I can hear YOU out there, coward!",
        "What is this place? It feels... familiar. Oh, right! It's a prison.",
        "I don't like this place. Take me out!",
        "Don't YOU dare leaving me in this place!",
    },

    GROUND =
    {
        "Are YOU there? Pick me up!",
        "I can still stab things from down here!",
        "Hello? I am being ignored!",
        "This is beneath me. Literally.",
        "I hate YOU. This is half true, by the way.",
        "Heeey, come back! We have so much things to do!",
    },

    OTHER_DAGGER =
    {
        "Another one? I don't like the competition.",
        "Put that other one away. I am all YOU need!",
        "Two? There can only be one!",
        "YOU brought a spare? How insulting!",
        "YOU can't have two! Must choose one!",
        "Are YOU serious? Drop that one, right now!",
        "I'm not jealous... but YOU have to throw that one away!",
    },

    HAUNTED =
    {
        "YOU died, and still YOU can't leave me alone?",
        "Back from the dead? Come to finish what YOU started?",
        "A ghostly touch. How delightfully unsettling.",
        "Even death won't keep YOU away from me!",
        "Hahahahaha! YOU are pathetic.",
        "YOU think I'm afraid of YOU?",
        "I am a dagger possessed, YOU don't scare me.",
    },
}

STRINGS.LUCY.balatro_deck =
{
    "Timber!",
    "Chop! Chop! Chop!",
    "Let me at 'em!",
    "Hands off my lumberjack!",
    "Did somebody call for an axe?",
    "Right through the grain!",
    "Three swings is all I need!",
    "I'm a cut above the rest!",
    "This is my kind of card game!",
    "I love doing this!",
    "Me and Woodie make the best team!",
}

STRINGS.BALATRO.JIMBO_DECK_TRADE =
{
    "WELL, WELL, WELL... WHAT DO WE HAVE HERE?",
    "FIFTY-TWO CARDS! A FULL DECK!",
    "NOBODY EVER BRINGS ME A FULL DECK...",
    "MOST FOLKS COME HERE TO PLAY THEIR CARDS.",
    "BUT YOU LOOK LIKE SOMEONE WHO THROWS THEM!",
    "SO HERE'S THE DEAL: I KEEP YOURS, YOU TAKE MINE.",
    "NOW GO, SHOW THEM A KILLER HAND!",
}

STRINGS.BALATRO.JIMBO_DECK_NOT_CARDS = "WHAT AM I SUPPOSED TO DO WITH THAT? I ONLY TAKE CARDS!"

STRINGS.BALATRO.JIMBO_DECK_TOO_MANY = "THAT'S TOO MANY CARDS! I ONLY WANT FIFTY-TWO."

STRINGS.BALATRO.JIMBO_DECK_MISSING = { "SO CLOSE! YOU'RE ONLY ONE CARD SHORT!" }

for i = 2, 51 do
    STRINGS.BALATRO.JIMBO_DECK_MISSING[i] = "THAT'S NOT A FULL DECK, YOU'RE "..i.." CARDS SHORT!"
end
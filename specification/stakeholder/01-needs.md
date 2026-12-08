# §1 Needs

"I" is the owner of the kalimba, who tunes it.

1. I want to tune my kalimba on my Mac laptop with an app that has a graphical user interface
   and listens through the laptop's internal microphone.
2. I want to see my kalimba on the screen and be guided through its keys from left to right.
3. The app is made for my kalimba with 21 keys; its layout is in [§3.2](03-evidence.md).
4. The app guides me through the tuning and shows the key I am supposed to tune next.
5. The app moves on to the next key by itself when the current key is tuned well: its pitch
   stays within the tolerance of §1.6 for about a second, so that a single lucky reading does
   not count.
6. A key is tuned well when it is within ±5 cents of its target note. (First written as "exact
   to <1 %"; 1 % is about ±17 cents and audible, so ±5 cents was chosen.)
   Proposal from the discussion: the measurement is accurate to about ±1 cent.
7. I want to hear the target note of the current key as a sine tone, and see the waveform of
   what the microphone records from my kalimba. The tone plays when I ask for it (by clicking
   the current key or a button); while it plays, the app does not listen, so that it does not
   measure its own tone.
8. The app shows the picture `kalimba-picture-bg.png` ([§3.1](03-evidence.md)) as my kalimba.
9. The kalimba picture is my user interface for tuning: the current key is marked on it, and I
   select keys on it.
10. The target notes are computed from the reference pitch A4 = 440 Hz; I can change the
    reference pitch (for example to 432 or 442 Hz).
11. Besides the guided order, I can select any key by clicking its tine, go back to the
    previous key and skip a key.
12. The app shows how far the current key is off (in cents, too high or too low) and which way
    to adjust its tine: a tine sounds lower when it is longer.
13. After the last key, the app shows a summary of all 21 keys with their final deviation; from
    there I can tune again.
14. The keys are labelled as on my tines: letter and number with the octave dots, plus the
    scientific name (for example C6).
15. The app starts with the internal microphone; I can choose another input (an external or
    USB microphone) in the settings.
16. When the app starts, it shows the splash screen `splash-screen.png`
    ([§3.4](03-evidence.md)).
17. Every release carries the app: I download it from the release page and install it on my
    Mac, without building it myself. The release is the only way the app is published; not
    through the App Store.

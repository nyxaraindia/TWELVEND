# Dialogue

All dialogue lives in `game/autoload/narrative.gd`. The old man's conversation
is a node graph: each node has a speaker, text, and either `next` or `choices`,
with optional `event` and `end` flags. Choice order is the order shown on
screen and the number keys 1–9 select them.

## The Old Man — graph

```
start ──▶ menu
menu ├─ "Who are you?" ───────────────▶ who ──▶ menu2
     ├─ "How long have you lived here?" ▶ howlong ──▶ menu2
     ├─ "Did you write the letter?" ────▶ letter ──▶ menu2
     └─ "What do you want from me?" ────▶ want ──▶ finish ──▶ picture [end]
menu2 ├─ "Have we met before?" ────────▶ met ──▶ menu2
      ├─ "What is this room?" ─────────▶ room ──▶ menu2
      └─ "What do you want from me?" ──▶ want ──▶ finish ──▶ picture [end]
```

`picture` fires `oldman_done`, which unlocks the table photograph. There is no
way to fail or exit the conversation early; the only closure is to ask what he
wants and look at the picture.

## Full text

**The Old Man:** You took longer than I expected.

**You:** The lantern makes a small circle of the room. He sits outside it.

Choices:
1. Who are you?
2. How long have you lived here?
3. Did you write the letter?
4. What do you want from me?

**The Old Man (who):** That depends on who is asking.

**The Old Man (howlong):** Long enough to know when someone is coming back.

**The Old Man (letter):** You already know the answer. You never remember.

**The Old Man (want):** Nothing. I am only waiting for you to finish.

**You:** He waits. The rain has stopped somewhere above the ceiling.

Choices:
1. Have we met before?
2. What is this room?
3. What do you want from me?

**The Old Man (met):** You ask that every time.

**The Old Man (room):** It is the room you kept for yourself. You only ever
visit it at the end.

**You (finish):** Finish what?

**The Old Man (picture):** The picture. Look at it.

## Writing rules for this game

- The player never speaks in their own voice; dialogue options are actions or
  questions, and "You" lines describe the body, not opinions.
- The old man never explains the house. He confirms what the player already
  suspects and refuses to name it.
- Documents carry exposition; dialogue carries dread. Do not swap them.
- No line should use the words "ghost", "curse" or "ritual". The house is a
  house. The horror is that it is behaving like a memory.
- End conversations on an action the player must take, not on a revelation.

## Barks and subtitles

Short lines are played as subtitles by `main.gd` at fixed story beats:

- Chapter 3: "The letter asked you to return. The front door was already open."
- Midnight: "Somewhere below the courtyard, a clock begins to strike."
- Chapter 4: "At the end of the north corridor, there is a door that was not
  there before."
- Thirteenth Room: "A table. Two chairs. The old man is seated on the far side,
  as if he has been here all evening."
- After `oldman_done`: "He gestures at the photograph on the table. He does not
  look at it."
- Chapter 5: "The front door is bricked over. The house is still counting."
- Escape: "The rain takes your face. Behind you, the door closes without a
  sound."
- Corridor loop: "You have walked this corridor before. You are certain of it."
- Front door in Chapter 5: "You put your hand against the door. It is brick, all
  the way through. The brick is warm."

## Ending monologue

> An empty boat waits at the water. It is the same boat that brought you. You do
> not remember tying it.
>
> You will find your way back.
>
> Halfway across, you feel paper in your pocket. You do not remember putting it
> there.
>
> Thank you for coming back.
>
> Some mysteries do not end when you escape them.

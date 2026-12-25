# Five ideas for the Pomo desktop companion

Imagine starting a 25-minute Focus session. Pomo puts on headphones, opens a
tiny laptop and gets to work alongside you. Every so often, Pomo pauses to
think. When the timer ends, Pomo closes the laptop, smiles and stretches.

This note explores five ways to make Pomo feel like a work partner.
See the [companion documentation](pomo-companion.md) for current behavior.

## 1. Lifelike movement and physical reactions

Pomo's current thinking pose repeats every six seconds. Keep that familiar
pose, but vary the timing of blinks, glances and small shifts in posture so
the repetition is harder to spot during a long session.

- When the pointer comes close, Pomo glances at it, then returns to work.
- As the user drags Pomo, the body leans, feet swing and leaves trail
  the movement. On release, Pomo lands with a small bounce and regains
  balance. The window stays where the user placed it.
- Between sessions, Pomo occasionally looks around, scratches their head
  or shifts from foot to foot. After a long idle spell, a yawn gives way
  to a nap.

## 2. Working together through body doubling

Give Pomo a parallel activity that follows the user's Focus session. Someone
writing code might choose the laptop. Someone studying might prefer to see
Pomo reading a book, sketching or taking notes.

| Moment | What Pomo does in the laptop scene |
| --- | --- |
| Work starts | Puts on headphones and opens the laptop. |
| Work continues | Types in short bursts, occasionally looking up to think. |
| Pause and resume | Leans back, then returns to the keyboard when work resumes. |
| Short break | Stretches and takes a sip of coffee. |
| Long break | Sets the laptop aside and lies down to rest. |
| Session complete | Closes the laptop with a satisfied smile. |

Keep the largest movements at transitions. During focused work, the user
should be able to glance over and see Pomo concentrating without having
their attention repeatedly drawn away.

## 3. Personality and reactions that fit the moment

Today, completing a task and finishing a work interval both trigger the
same happy reaction. Give different moments their own gestures.

- Greet an early start with a sleepy wave and a return after time away
  with an enthusiastic welcome.
- Give a thumbs-up for the first task of the day. Save a bigger celebration
  for finishing a task that took several work intervals.
- After several intervals, stretch as a gentle invitation to take a break.
- Respond to repeated taps with a shy smile, a laugh or a peek through
  both hands. Keep the controls responsive throughout.

A choice of calm, energetic, shy or mischievous personalities could change
how Pomo expresses the same event. Every personality should welcome users
back without making them feel guilty about missed days or unfinished work.

## 4. Personalization and collectibles

Let users recognize their own Pomo at a glance while preserving the tomato
silhouette and leafy crown. Options could include glasses, headphones, hats,
scarves, leaf shapes, subtle color variations and seasonal outfits. Users
could also choose the mug, laptop or notebook Pomo uses during a session.

Milestones could unlock special items or rare animations. For example, 50
hours of focus could earn gold headphones, and 100 study sessions could
earn a pair of professor's glasses. These thresholds are illustrative.

## 5. Pomo Garden

Give Pomo a small 3D garden in a separate window. Over a month or a year,
the garden becomes a visual record of the user's work.

- Each completed work interval gives Pomo a seed.
- Completing tasks helps plants grow.
- Pomo plants a distinctive tree for each finished project.
- Pomo waters the plants, rests in the shade and harvests ripe fruit.

The garden stays as the user left it while they are away. Nothing withers,
and returning never creates a backlog of chores.

## Suggested first experiment

Combine the first two ideas in one laptop scene. Try a full 25-minute
session with a pause, a return to work and a break. Does Pomo feel like a
work partner? Do any repeated movements pull attention away from the task?

Use the existing Focus state to drive the scene. Follow the
[desktop companion design rules](design-system.md#pomo-desktop-companion)
for interaction and motion. In Quiet or Reduce Motion mode, a still pose
with the laptop open or closed can communicate the same change.

For planning purposes, movement and contextual reactions look like medium
effort. Working scenes and interchangeable accessories likely need more 3D
authoring. The garden is the largest idea because it adds a separate scene
and progress that persists across sessions.

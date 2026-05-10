insert into public.exercises (id, name, body_part, difficulty)
values
  ('shoulder-flexion', 'Shoulder Flexion', 'Shoulder', 'Beginner'),
  ('shoulder-abduction', 'Shoulder Abduction', 'Shoulder', 'Moderate'),
  ('heel-slides', 'Heel Slides', 'Knee', 'Beginner'),
  ('straight-leg-raises', 'Straight Leg Raises', 'Hip', 'Moderate')
on conflict (id) do update
set
  name = excluded.name,
  body_part = excluded.body_part,
  difficulty = excluded.difficulty;

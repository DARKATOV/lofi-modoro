// Copyright (c) 2026 Antonio Leonardo Pérez Pereira (DARKATOV) — ATO LABS.
// Todos los derechos reservados.

/// Pensamientos motivadores originales del proyecto (sin citas de terceros).
const dailyThoughts = <String>[
  'No hace falta terminarlo todo hoy. Hace falta empezar el siguiente bloque.',
  'Veinticinco minutos de foco valen más que tres horas de intención.',
  'Lo difícil se vuelve fácil a fuerza de hacerlo en trozos pequeños.',
  'Tu yo de mañana te agradecerá lo que avances ahora.',
  'La constancia gana a la inspiración: la inspiración llega trabajando.',
  'Una tarea tachada es una prueba de que puedes con la siguiente.',
  'Descansar también es parte del trabajo bien hecho.',
  'No compitas con nadie: compite con tu versión de ayer.',
  'Si te parece enorme, divídelo hasta que te parezca ridículo.',
  'El progreso lento sigue siendo progreso.',
  'Hoy no tiene que ser perfecto. Tiene que estar hecho.',
  'Apaga el ruido, enciende el foco.',
  'Cada pomodoro es una pequeña promesa cumplida contigo.',
  'Lo que repites cada día acaba siendo quien eres.',
  'Empieza por lo que más pereza te da; el resto del día será cuesta abajo.',
  'La claridad llega cuando dejas de hacer cinco cosas a la vez.',
  'No esperes a tener ganas: las ganas aparecen cuando ya has empezado.',
  'Un buen descanso convierte el cansancio en energía para el siguiente paso.',
  'Pequeños avances diarios construyen grandes resultados.',
  'Concéntrate en el paso que tienes delante, no en toda la escalera.',
  'La disciplina es elegir lo que quieres por encima de lo que te apetece ahora.',
  'Hoy es un buen día para cerrar algo que tenías pendiente.',
  'Tu atención es tu recurso más valioso: gástala en lo que importa.',
  'Equivocarse rápido es aprender rápido.',
  'Una mente descansada resuelve en minutos lo que una cansada no resuelve en horas.',
  'Lo importante rara vez es urgente: dale hoy su bloque de tiempo.',
  'Celebra lo que has hecho, no solo lo que te falta.',
  'Menos pestañas abiertas, más ideas cerradas.',
  'El foco no se encuentra: se entrena, bloque a bloque.',
  'Si hoy solo haces una cosa bien, que sea la más importante.',
  'La motivación te arranca; el hábito te mantiene en marcha.',
  'Respira, bebe agua y vuelve a empezar: así se avanza.',
  'Haz que este bloque cuente; el siguiente ya llegará.',
  'Terminar es una habilidad. Practícala hoy.',
  'Lo que hoy te cuesta, mañana te saldrá solo.',
  'No necesitas más tiempo, necesitas menos distracciones.',
  'Cada día es una página nueva: escríbela con calma y con intención.',
  'Tu ritmo es válido aunque no sea el de los demás.',
  'Hecho es mejor que perfecto, y perfecto llega con la práctica.',
  'Pon música, pon el temporizador y deja que el trabajo fluya.',
];

/// Pensamiento del día: el mismo durante todo el día y distinto al de ayer.
/// Usa la fecha local (no se guarda nada).
String thoughtOfTheDay([DateTime? now]) {
  final d = now ?? DateTime.now();
  final day = DateTime.utc(d.year, d.month, d.day)
          .difference(DateTime.utc(2026, 1, 1))
          .inDays;
  // 17 es coprimo con la longitud de la lista (40): recorre todos sin repetir
  // y dos días seguidos nunca coinciden.
  final index = (day * 17) % dailyThoughts.length;
  return dailyThoughts[index < 0 ? index + dailyThoughts.length : index];
}

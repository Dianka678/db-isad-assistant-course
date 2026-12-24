import { recommendProjects } from './подбор-проектов.js';

// В портале эти данные читает сервер. Для защиты используем два вымышленных профиля.
const profiles = {
  analyst: ['SQL'],
  developer: ['React'],
};
const positions = [
  { id: 1, role_id: 1, title: 'Отчёты по успеваемости', description: 'Анализ данных', position: 'Аналитик', skills: 'SQL', free_places: 1 },
  { id: 2, role_id: 2, title: 'Личный кабинет', description: 'Учебный портал', position: 'Frontend', skills: 'React', free_places: 2 },
  { id: 3, role_id: 3, title: 'Архив кафедры', description: 'Каталог', position: 'Разработчик', skills: 'SQL React', free_places: 0 },
];
export function printRecommendations(profile = 'analyst') {
  if (!Object.hasOwn(profiles, profile)) {
    console.error('Выберите профиль analyst или developer.');
    process.exit(1);
  }
  const { positions: matches } = recommendProjects('', positions, profiles[profile]);
  for (const match of matches) {
    console.log(`${match.title} · ${match.position} · ${match.reasons.join(', ')} · мест: ${match.free_places}`);
  }
}

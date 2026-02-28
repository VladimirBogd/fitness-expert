import clips
import os

BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CLIPS_FILE = os.path.join(BASE_DIR, 'knowledge_base', 'fitness.clp')


def get_recommendations(user_data: dict) -> dict:
    env = clips.Environment()
    env.load(CLIPS_FILE)

    fact_str = (
        f"(user "
        f"(age {user_data['age']}) "
        f"(gender {user_data['gender']}) "
        f"(goal {user_data['goal']}) "
        f"(level {user_data['level']}) "
        f"(bmi {float(user_data['bmi'])}) "
        f"(weight {float(user_data['weight'])}) "
        f"(height {int(user_data['height'])}) "
        f"(days {int(user_data['days'])}) "
        f"(duration {int(user_data['duration'])}) "
        f"(equipment {user_data['equipment']}) "
        f"(health {user_data['health']}))"
    )

    env.assert_string(fact_str)
    env.run()

    recommendations = []
    fired_rules = []

    for fact in env.facts():
        template_name = fact.template.name

        if template_name == 'recommendation':
            recommendations.append({
                'category': str(fact['category']),
                'text': str(fact['text']),
                'priority': str(fact['priority']),
            })

        elif template_name == 'fired-rule':
            fired_rules.append({
                'rule': str(fact['name']),
                'reason': str(fact['reason']),
            })

    return {
        'recommendations': recommendations,
        'explanation': fired_rules,
    }
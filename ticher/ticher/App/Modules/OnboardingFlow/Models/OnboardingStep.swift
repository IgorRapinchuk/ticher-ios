//
//  OnboardingFirstStep.swift
//  ticher
//
//  Created by Игорь(англ) on 15.05.24.
//

import Foundation
import UIKit

enum OnboardingType: Int {
    case metric = 1
    case activity
    case want
    case sport
    case sleep
    case health
    case healthDescritpion
    case stress
    case goal
    
    func getTitleString() -> String {
        switch self {
        case .metric:
            "1. Метрики"
        case .activity:
            "2. Активность"
        case .want:
            "3. Хотьба"
        case .sport:
            "4. Спорт"
        case .sleep:
            "5. Сон"
        case .health:
            "6. Здровье"
        case .healthDescritpion:
            "6. Здровье"
        case .stress:
            "7. Стресс"
        case .goal:
            "8. Цель"
        }
    }
    
    func getImage() -> UIImage? {
        switch self {
        case .metric:
            UIImage(named: "onboardingStep1")
        case .activity:
            UIImage(named: "onboardingStep2")
        case .want:
            UIImage(named: "onboardingStep3")
        case .sport:
            UIImage(named: "onboardingStep4")
        case .sleep:
            UIImage(named: "onboardingStep5")
        case .health:
            UIImage(named: "onboardingStep6")
        case .healthDescritpion:
            UIImage(named: "onboardingStep6")
        case .stress:
            UIImage(named: "onboardingStep7")
        case .goal:
            UIImage(named: "onboardingStep8")
        }
    }
    
    func getQuestion() -> String? {
        switch self {
        case .activity:
            return "Как Вы оцениваете свою повседневную активность?"
        case .want:
            return "Если у Вас есть трекер, то сколько шагов в день Вы делаете?"
        case .sport:
            return "Ходите ли в спортзал, бегаете, плаваете, занимаетейь йогой?"
        case .sleep:
            return "Какой у Вас сон?"
        case .health:
            return "Есть ли у Вас какие-нибудь заболевания?"
        case .stress:
            return "Как часто Вы испытываете стресс?"
        case .goal:
            return "Какая оснвоная Ваша цель?"
        default:
            return nil
        }
    }
    
    func getVariants() -> [OnboardingSelectableView.ViewModel]? {
        switch self {
        case .activity:
            return [
                OnboardingSelectableView.ViewModel(
                    id: 0,
                    title: "Активен как пчела, вечно в движении"
                ),
                OnboardingSelectableView.ViewModel(
                    id: 1,
                    title: "Как у всех, работа-дом, пешком до остановки"
                ),
                OnboardingSelectableView.ViewModel(
                    id: 2,
                    title: "Работаю из дома, лежу чаще, чем стою"
                ),
                OnboardingSelectableView.ViewModel(
                    id: 3,
                    title: "Я люблю батонить, активность минимальная"
                )
            ]
        case .want:
            return [
                OnboardingSelectableView.ViewModel(
                    id: 0,
                    title: "Больше 10.000"
                ),
                OnboardingSelectableView.ViewModel(
                    id: 1,
                    title: "2.000 - 10.000"
                ),
                OnboardingSelectableView.ViewModel(
                    id: 2,
                    title: "Меньше 2.000"
                ),
                OnboardingSelectableView.ViewModel(
                    id: 3,
                    title: "У меня нет трекера / Нет данных о кол-ве шагов в день"
                )
            ]
        case .sport:
            return [
                OnboardingSelectableView.ViewModel(
                    id: 0,
                    title: "Не хожу"
                ),
                OnboardingSelectableView.ViewModel(
                    id: 1,
                    title: "Выкладываюсь на все 200%"
                ),
                OnboardingSelectableView.ViewModel(
                    id: 2,
                    title: "Редкие тренировки"
                ),
                OnboardingSelectableView.ViewModel(
                    id: 3,
                    title: "Хожу, только чтобы поделать фоточки и пообщаться"
                )
            ]
        case .sleep:
            return [
                OnboardingSelectableView.ViewModel(
                    id: 0,
                    title: "Сплю как младенец по 7-8 часов в сутки"
                ),
                OnboardingSelectableView.ViewModel(
                    id: 1,
                    title: "Ложусь поздно, встаю рано, в среднем сплю по 5-6 часов"
                ),
                OnboardingSelectableView.ViewModel(
                    id: 2,
                    title: "Сплю всего лишь 4-5 часов в сутки"
                ),
                OnboardingSelectableView.ViewModel(
                    id: 3,
                    title: "Что такое сон? Сплю по 3-4 часов в сутки"
                )
            ]
        case .health:
            return [
                OnboardingSelectableView.ViewModel(
                    id: 0,
                    title: "Да"
                ),
                OnboardingSelectableView.ViewModel(
                    id: 1,
                    title: "Нет"
                ),
                OnboardingSelectableView.ViewModel(
                    id: 2,
                    title: "Затрудняюсь ответить"
                )
            ]
        case .stress:
            return [
                OnboardingSelectableView.ViewModel(
                    id: 0,
                    title: "Не пробиваем(а) как удав"
                ),
                OnboardingSelectableView.ViewModel(
                    id: 1,
                    title: "Средний уровень, раздражающие факторы на работе/учебе"
                ),
                OnboardingSelectableView.ViewModel(
                    id: 2,
                    title: "Сильный стресс, напряженная работа/учеба, много всего и сразу"
                ),
                OnboardingSelectableView.ViewModel(
                    id: 3,
                    title: "Постоянный стресс, другого состояния уже давно не было"
                )
            ]
        case .goal:
            return [
                OnboardingSelectableView.ViewModel(
                    id: 0,
                    title: "Похудеть к лету"
                ),
                OnboardingSelectableView.ViewModel(
                    id: 1,
                    title: "Попробовать новую диету"
                ),
                OnboardingSelectableView.ViewModel(
                    id: 2,
                    title: "Обрести новые привычки и знания"
                ),
                OnboardingSelectableView.ViewModel(
                    id: 3,
                    title: "Набрать массу тела"
                )
            ]
        default:
            return nil
        }
    }
    
    static func getSelectableAll() -> [OnboardingSelectableStepView.ViewModel] {
        [
            OnboardingSelectableStepView.ViewModel(
                type: OnboardingType.activity,
                title: OnboardingType.activity.getQuestion() ?? String(),
                selectViewModels: OnboardingType.activity.getVariants()
            ),
            OnboardingSelectableStepView.ViewModel(
                type: OnboardingType.want,
                title: OnboardingType.want.getQuestion() ?? String(),
                selectViewModels: OnboardingType.want.getVariants()
            ),
            OnboardingSelectableStepView.ViewModel(
                type: OnboardingType.sport,
                title: OnboardingType.sport.getQuestion() ?? String(),
                selectViewModels: OnboardingType.sport.getVariants()
            ),
            OnboardingSelectableStepView.ViewModel(
                type: OnboardingType.sleep,
                title: OnboardingType.sleep.getQuestion() ?? String(),
                selectViewModels: OnboardingType.sleep.getVariants()
            ),
            OnboardingSelectableStepView.ViewModel(
                type: OnboardingType.health,
                title: OnboardingType.health.getQuestion() ?? String(),
                selectViewModels: OnboardingType.health.getVariants()
            ),
            OnboardingSelectableStepView.ViewModel(
                type: OnboardingType.stress,
                title: OnboardingType.stress.getQuestion() ?? String(),
                selectViewModels: OnboardingType.stress.getVariants()
            ),
            OnboardingSelectableStepView.ViewModel(
                type: OnboardingType.goal,
                title: OnboardingType.goal.getQuestion() ?? String(),
                selectViewModels: OnboardingType.goal.getVariants()
            )
        ]
    }
}

enum OnboardingWithoutHealthType: Int {
    case metric = 1
    case activity
    case want
    case sport
    case sleep
    case health
    case stress
    case goal
    
    func getTitleString() -> String {
        switch self {
        case .metric:
            "1. Метрики"
        case .activity:
            "2. Активность"
        case .want:
            "3. Хотьба"
        case .sport:
            "4. Спорт"
        case .sleep:
            "5. Сон"
        case .health:
            "6. Здровье"
        case .stress:
            "7. Стресс"
        case .goal:
            "8. Цель"
        }
    }
    
    func getImage() -> UIImage? {
        switch self {
        case .metric:
            UIImage(named: "onboardingStep1")
        case .activity:
            UIImage(named: "onboardingStep2")
        case .want:
            UIImage(named: "onboardingStep3")
        case .sport:
            UIImage(named: "onboardingStep4")
        case .sleep:
            UIImage(named: "onboardingStep5")
        case .health:
            UIImage(named: "onboardingStep6")
        case .stress:
            UIImage(named: "onboardingStep7")
        case .goal:
            UIImage(named: "onboardingStep8")
        }
    }
}

enum OnboardingFirstStep: Int {
    case gender
    case weight
    case age
    case height
}

enum OnboardingGender: Int {
    case female
    case male
    
    func getGenderString() -> String {
        switch self {
        case .female:
            return "Женщина"
        case .male:
            return "Мужчина"
        }
    }
}

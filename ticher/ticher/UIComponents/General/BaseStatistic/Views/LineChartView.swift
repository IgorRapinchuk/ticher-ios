import SwiftUI
import Charts

enum LineChartType: String, CaseIterable, Plottable {
    case caloriesMix = "CaloriesMix"
    case stepsMix = "StepsMix"
    case steps = "Steps"
    case weight = "Weight"
    case neck = "Neck"
    case waist = "Waist"
    case hips = "Hips"
    case proteins = "Proteins"
    case fats = "Жиры"
    case carbohydrates = "Углеводы"
    
    var color: UIColor {
        switch self {
        case .caloriesMix, .hips, .weight: return UIColor("3A5AFE")
        case .stepsMix, .waist, .carbohydrates: return UIColor("7FE47E")
        case .steps, .neck, .fats: return .violet
        case .proteins: return UIColor("FF8754")
        }
    }
    
    var title: String {
        switch self {
        case .caloriesMix: return "Калории"
        case .hips: return "Бедра"
        case .weight: return "Вес"
        case .waist: return "Талия"
        case .stepsMix, .steps: return "Шаги"
        case .neck: return "Шея"
        case .proteins: return "Белки"
        case .fats: return "Жиры"
        case .carbohydrates: return "Углеводы"
        }
    }
}

struct LineChartData {
    var id = UUID()
    var date: Date
    var value: Double
    
    var type: LineChartType
    var stride: Double
    var appendingLabel: String
}

struct LineChartView: View {
    
    var data: [LineChartData]
    
    init(data: [LineChartData]) {
        self.data = data
    }
    
    var body: some View {
        
        Chart {
            ForEach(data, id: \.id) { item in
                LineMark(
                    x: .value("Date", item.date),
                    y: .value("Value", item.value)
                )
                
                .foregroundStyle(Color(item.type.color))
                .foregroundStyle(by: .value("Plot", item.type))
                .interpolationMethod(.catmullRom)
                .lineStyle(.init(lineWidth: 2))
            }
        }
        .chartScrollableAxes(.horizontal)
        .chartLegend(.hidden)
        .chartXAxis() {
            AxisMarks(
                position: .bottom,
                values: data.map { $0.date }
            ) { value in
                AxisValueLabel(anchor: .topLeading) {
                    if let dateValue = value.as(Date.self) {
                        let date = MainDateFormatter.string(from: dateValue, with: .formatddMM)
                        Text("\(date)")
                            .font(Font(UIFont(font: FontFamily.Geologica.regular, size: 12)))
                            .foregroundStyle(Color(uiColor: .lightGray))
                    }
                }
            }
        }
        .chartYAxis() {
            AxisMarks(
                preset: .extended,
                position: .leading,
                values: .stride(by: data.first?.stride ?? Double())
            ) { value in
                AxisGridLine(centered: true).foregroundStyle(Color(UIColor.lightGray))
                AxisValueLabel(anchor: .trailing) {
                    if let doubleValue = value.as(Double.self) {
                        Text("\(doubleValue.rounded(toPlaces: 2).cleanUnwrapped) \(data.first?.appendingLabel ?? "")")
                            .font(Font(UIFont(font: FontFamily.Geologica.regular, size: 12)))
                            .foregroundStyle(Color(uiColor: .lightGray))
                    }
                }
            }
        }
    }
}

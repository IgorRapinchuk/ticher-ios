import SwiftUI
import Charts

enum LineChartType: String, CaseIterable, Plottable {
    case caloriesMix = "CaloriesMix"
    case stepsMix = "StepsMix"
    case steps = "Steps"
    case weight = "Weight"
    
    var color: Color {
        switch self {
        case .caloriesMix: return Color(UIColor("3A5AFE"))
        case .stepsMix, .weight: return Color(UIColor("7FE47E"))
        case .steps: return Color(.violet)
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
                
                .foregroundStyle(item.type.color)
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
                AxisValueLabel(anchor: .top) {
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

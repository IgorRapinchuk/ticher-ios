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
    var isPercent: Bool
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
        .chartXAxis {
            AxisMarks(
                position: .bottom,
                values: data.map { $0.date }
            ) { value in
                AxisValueLabel() {
                    if let dateValue = value.as(Date.self) {
                        let date = MainDateFormatter.string(from: dateValue, with: .formatddMM)
                        Text("\(date)")
                            .font(Font(UIFont(font: FontFamily.Geologica.regular, size: 12)))
                            .foregroundStyle(Color(uiColor: .lightGray))
                    }
                }
            }
        }
        .chartYAxis {
            if data.first?.isPercent == true {
                AxisMarks(
                    format: Decimal.FormatStyle.Percent.percent.scale(1),
                    preset: .extended,
                    position: .leading,
                    values: .stride(by: data.first?.stride ?? Double()),
                    stroke: StrokeStyle(lineWidth: 0.5)
                )
            } else {
                AxisMarks(
                    preset: .extended,
                    position: .leading,
                    values: .stride(by: data.first?.stride ?? Double()),
                    stroke: StrokeStyle(lineWidth: 0.5)
                )
            }
        }
    }
}

//var chartData : [LineChartData] = {
//    let sampleDate = Date().dateByAddingDays(10)
//    var temp = [LineChartData]()
//    
//    // Line 1
//    for i in 0..<8 {
//        let value = Double.random(in: 0...100)
//        temp.append(
//            LineChartData(
//                date: sampleDate.dateByAddingDays(i),
//                value: value,
//                type: .caloriesMix,
//                stride: 20,
//                appendingLabel: "%"
//            )
//        )
//    }
//    
//    // Line 2
//    for i in 0..<8 {
//        let value = Double.random(in: 0...100)
//        temp.append(
//            LineChartData(
//                date: sampleDate.dateByAddingDays(i),
//                value: value,
//                type: .stepsMix,
//                stride: 20,
//                appendingLabel: "%"
//            )
//        )
//    }
//    
//    return temp
//}()

import SwiftUI
import Charts

enum BarChartType: String, CaseIterable, Plottable {
    case light = "Light"
    case medium = "Medium"
    case hard = "Hard"
    case cardio = "Cardio"
    
    var color: Color {
        switch self {
        case .light: return Color(UIColor("7FE47E"))
        case .medium: return Color(.violet)
        case .hard: return Color(UIColor("FF8754"))
        case .cardio: return Color(UIColor("3A5AFE"))
        }
    }
    
}

struct BarChartData {
    var id = UUID()
    var date: Date
    var value: [ValueData]
    
    var stride: Double
    
    struct ValueData {
        let type: BarChartType
        let value: Double
    }
}

struct BarChartView: View {
    
    var data: [BarChartData]
    
    init(data: [BarChartData]) {
        self.data = data
    }
    
    var body: some View {
        
        Chart {
            AreaMark(xStart: .value("Date", data.first?.date.dateByAddingDays(-1) ?? Date()), xEnd: .value("Date", data.first?.date.dateByAddingDays(data.count) ?? Date()), y: .value("Min", 0))

            
            ForEach(data, id: \.id) { item in
                ForEach(item.value, id: \.type) { value in
                    BarMark(
                        x: .value("Date", item.date),
                        y: .value("Value", value.value)
                    )
                    .foregroundStyle(value.type.color)
                    .foregroundStyle(by: .value("Plot", value.type))
                    .interpolationMethod(.catmullRom)
                    .cornerRadius(8)
                }
            }
        }
        .chartScrollableAxes(.horizontal)
        .chartLegend(.hidden)
        .chartXAxis {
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
        .chartYAxis {
            AxisMarks(
                position: .leading,
                values: .stride(by: data.first?.stride ?? Double())
            ) { value in
                AxisGridLine(centered: true).foregroundStyle(Color(UIColor.lightGray))
                AxisValueLabel(anchor: .trailing) {
                    if let doubleValue = value.as(Double.self) {
                        Text("\(doubleValue.rounded(toPlaces: 2).cleanUnwrapped)")
                            .font(Font(UIFont(font: FontFamily.Geologica.regular, size: 12)))
                            .foregroundStyle(Color(uiColor: .lightGray))
                    }
                }
            }
        }
    }
}

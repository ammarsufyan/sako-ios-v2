import SwiftUI
import Charts

// Model data untuk charts
struct WeeklyData: Identifiable {
    let id = UUID()
    let week: String
    let value: Int
}

struct ChartValueTooltip: View {
    let title: String
    let value: String

    var body: some View {
        VStack(spacing: 2) {
            Text(title)
                .font(.subheadline.weight(.medium))
            Text(value)
                .font(.callout.weight(.semibold))
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color.sakoGreen)
        )
        .fixedSize()
    }
}

struct LineChartView: View {
    var data: [WeeklyData]
    @State private var selectedWeek: String?
    
    // Get the selected data point
    private var selectedWeekData: WeeklyData? {
        guard let selectedWeek else { return nil }
        return data.first { $0.week == selectedWeek }
    }
    
    var body: some View {
        Chart {
            ForEach(data) { item in
                LineMark(
                    x: .value("Minggu", item.week),
                    y: .value("Nilai", item.value)
                )
                .foregroundStyle(weekColor(for: item))
                .lineStyle(StrokeStyle(lineWidth: 2))
                
                PointMark(
                    x: .value("Minggu", item.week),
                    y: .value("Nilai", item.value)
                )
                .foregroundStyle(weekColor(for: item))
                .symbolSize(30)
                
                // Annotation for selected point
                if let selectedData = selectedWeekData, selectedData.week == item.week {
                    PointMark(
                        x: .value("Minggu", item.week),
                        y: .value("Nilai", item.value)
                    )
                    .foregroundStyle(.clear)
                    .symbolSize(0)
                    .annotation(
                        position: .top,
                        spacing: 6,
                        overflowResolution: .init(x: .fit(to: .chart), y: .fit(to: .chart))
                    ) {
                        ChartValueTooltip(
                            title: "Pendapatan",
                            value: "Rp\(item.value.formattedWithSeparator())"
                        )
                    }
                }
            }
        }
        .chartXSelection(value: $selectedWeek.animation(nil))
        .chartYAxis {
            AxisMarks(position: .leading) { value in
                if let intValue = value.as(Int.self) {
                    AxisGridLine()
                        .foregroundStyle(Color.gray.opacity(0.5))
                    
                    AxisValueLabel {
                        if intValue == 0 {
                            Text("Rp0")
                        } else if intValue < 100_000 {
                            // Untuk nilai di bawah 100 ribu, tampilkan apa adanya
                            Text("Rp\(intValue / 1000) Ribu")
                        } else if intValue < 1_000_000 {
                            // Untuk nilai 100 ribu - 1 juta, bulatkan ke 100 ribu terdekat
                            let roundedHundredThousands = (intValue + 50_000) / 100_000
                            Text("Rp\(roundedHundredThousands * 100) Ribu")
                        } else {
                            // Untuk nilai 1 juta ke atas, bulatkan ke 1 juta terdekat
                            let roundedMillions = (intValue + 500_000) / 1_000_000
                            Text("Rp\(roundedMillions) Juta")
                        }
                    }
                    .foregroundStyle(.primary)
                }
            }
        }
        .chartXAxis {
            AxisMarks { _ in
                AxisGridLine()
                    .foregroundStyle(Color.gray.opacity(0.5))
                AxisValueLabel()
                    .foregroundStyle(.primary)
            }
        }
        .frame(height: 150)
        .chartLegend(.hidden)
    }

    private func weekColor(for item: WeeklyData) -> Color {
        if selectedWeek == nil || item.week == selectedWeekData?.week {
            return Color.sakoChartLine
        }
        return Color.sakoChartLine.opacity(0.3)
    }
}

struct BarChartView: View {
    var data: [WeeklyData]
    @State private var selectedWeek: String?
    
    // Get the selected data point
    private var selectedWeekData: WeeklyData? {
        guard let selectedWeek else { return nil }
        return data.first { $0.week == selectedWeek }
    }
    
    var body: some View {
        Chart {
            ForEach(data) { item in
                BarMark(
                    x: .value("Minggu", item.week),
                    y: .value("Nilai", item.value)
                )
                .foregroundStyle(weekColor(for: item))
                .lineStyle(StrokeStyle(lineWidth: 2))
                
                // Annotation for selected bar
                if let selectedData = selectedWeekData, selectedData.week == item.week {
                    PointMark(
                        x: .value("Minggu", item.week),
                        y: .value("Nilai", item.value)
                    )
                    .foregroundStyle(.clear)
                    .symbolSize(0)
                    .annotation(
                        position: .top,
                        spacing: 6,
                        overflowResolution: .init(x: .fit(to: .chart), y: .fit(to: .chart))
                    ) {
                        ChartValueTooltip(
                            title: "Pesanan",
                            value: "\(item.value)"
                        )
                    }
                }
            }
        }
        .chartXSelection(value: $selectedWeek.animation(nil))
        .chartYAxis {
            AxisMarks(position: .leading) { _ in
                AxisGridLine()
                    .foregroundStyle(Color.gray.opacity(0.5))
                AxisValueLabel()
                    .foregroundStyle(.primary)
            }
        }
        .chartXAxis {
            AxisMarks { _ in
                AxisGridLine()
                    .foregroundStyle(Color.gray.opacity(0.5))
                AxisValueLabel()
                    .foregroundStyle(.primary)
            }
        }
        .frame(height: 150)
        .chartLegend(.hidden)
    }

    private func weekColor(for item: WeeklyData) -> Color {
        if selectedWeek == nil || item.week == selectedWeekData?.week {
            return Color.sakoChartLine
        }
        return Color.sakoChartLine.opacity(0.3)
    }
}

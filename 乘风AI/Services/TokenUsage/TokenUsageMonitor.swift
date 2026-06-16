import Foundation
import Combine

class TokenUsageMonitor: ObservableObject {
    @Published var totalTokens: Int = 0
    @Published var todayTokens: Int = 0
    @Published var monthlyTokens: Int = 0
    
    private let userDefaults = UserDefaults.standard
    private let totalKey = "ChengFengAI_TotalTokens"
    private let todayKey = "ChengFengAI_TodayTokens"
    private let monthlyKey = "ChengFengAI_MonthlyTokens"
    private let lastDateKey = "ChengFengAI_LastTokenDate"
    
    init() {
        totalTokens = userDefaults.integer(forKey: totalKey)
        todayTokens = userDefaults.integer(forKey: todayKey)
        monthlyTokens = userDefaults.integer(forKey: monthlyKey)
        checkDate()
    }
    
    private func checkDate() {
        let calendar = Calendar.current
        let today = Date()
        
        if let lastDate = userDefaults.object(forKey: lastDateKey) as? Date {
            if !calendar.isDate(lastDate, inSameDayAs: today) {
                todayTokens = 0
                userDefaults.set(todayTokens, forKey: todayKey)
            }
            
            let lastMonth = calendar.component(.month, from: lastDate)
            let currentMonth = calendar.component(.month, from: today)
            if lastMonth != currentMonth {
                monthlyTokens = 0
                userDefaults.set(monthlyTokens, forKey: monthlyKey)
            }
        }
        
        userDefaults.set(today, forKey: lastDateKey)
    }
    
    func addTokens(_ count: Int) {
        totalTokens += count
        todayTokens += count
        monthlyTokens += count
        
        userDefaults.set(totalTokens, forKey: totalKey)
        userDefaults.set(todayTokens, forKey: todayKey)
        userDefaults.set(monthlyTokens, forKey: monthlyKey)
    }
    
    func estimateCost(tokens: Int) -> Double {
        let pricePerToken = 0.000002
        return Double(tokens) * pricePerToken
    }
    
    func formatCost(_ cost: Double) -> String {
        if cost < 0.01 {
            return String(format: "¥%.4f", cost)
        } else {
            return String(format: "¥%.2f", cost)
        }
    }
    
    func reset() {
        totalTokens = 0
        todayTokens = 0
        monthlyTokens = 0
        
        userDefaults.set(0, forKey: totalKey)
        userDefaults.set(0, forKey: todayKey)
        userDefaults.set(0, forKey: monthlyKey)
    }
    
    func formattedTokenCount(_ tokens: Int) -> String {
        if tokens >= 1000000 {
            return String(format: "%.2fM", Double(tokens) / 1000000.0)
        } else if tokens >= 1000 {
            return String(format: "%.2fK", Double(tokens) / 1000.0)
        } else {
            return "\(tokens)"
        }
    }
}

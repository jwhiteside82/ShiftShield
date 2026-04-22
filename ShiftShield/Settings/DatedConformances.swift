import Foundation

// MARK: - Dated Protocol Conformances
// Allows DataManagementView's generic filter to work on all model types.

extension ReadinessEntry: Dated {}
extension MoodEntry: Dated {}
extension WellnessCheckIn: Dated {}
extension PostCallCheckIn: Dated {}
extension StressEntry: Dated {}
extension MealLog: Dated {}
extension NapEntry: Dated {}
extension IMSAFEEntry: Dated {}

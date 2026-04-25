// Firebase Firestore Database Structure for Garments ERP
//
// Collections:
// - users (managed by Firebase Auth)
// - buyers
// - orders
// - fabrics
// - yarns
// - cuttings
// - bundles
// - stitching_logs
// - workers
// - qc_reports
// - packing
// - dispatch
// - expenses
// - salaries
//
// Subcollections:
// - orders/{orderId}/styles (embedded in order document)
// - orders/{orderId}/production_logs
// - bundles/{bundleId}/qc_checks
// - workers/{workerId}/performance_logs
//
// Indexes needed:
// - orders: buyerId, status, deliveryDate
// - bundles: orderId, currentStage
// - qc_reports: orderId, date
// - expenses: date, category
// - salaries: workerId, month
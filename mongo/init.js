db = db.getSiblingDB('MediFlowAuditDb');

// Collections
db.createCollection('audit_logs');
db.createCollection('medical_history');
db.createCollection('integration_logs');
db.createCollection('domain_events');

// Indexes
db.audit_logs.createIndex({ "timestamp": -1 });
db.audit_logs.createIndex({ "entityId": 1, "entityName": 1 });
db.medical_history.createIndex({ "patientId": 1 });
db.domain_events.createIndex({ "aggregateId": 1 });

// Seed Document
db.audit_logs.insertOne({
    entityName: "Patient",
    entityId: "SYSTEM-INIT",
    action: "CREATE",
    changes: { status: "Active" },
    timestamp: new Date(),
    user: "System"
});
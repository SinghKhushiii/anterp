import * as admin from "firebase-admin";
import {HttpsError, onCall} from "firebase-functions/v2/https";
import {onSchedule} from "firebase-functions/v2/scheduler";

admin.initializeApp();
const db = admin.firestore();

async function assertAdmin(uid?: string): Promise<void> {
  if (!uid) throw new HttpsError("unauthenticated", "Sign in as an admin.");
  const user = await db.collection("users").doc(uid).get();
  const data = user.data();
  if (data?.role !== "admin" || data?.status !== "active") {
    throw new HttpsError("permission-denied", "Only active admins can perform this action.");
  }
}

export const createRoleUser = onCall(async (request) => {
  await assertAdmin(request.auth?.uid);
  const {name, email, password, role, linkedId, status} = request.data ?? {};
  const allowedRoles = ["admin", "student", "corporate", "mentor", "finance", "employee"];
  if (!name || !email || !password || !allowedRoles.includes(role)) {
    throw new HttpsError("invalid-argument", "Name, email, password, and a valid role are required.");
  }
  const created = await admin.auth().createUser({
    email,
    password,
    displayName: name,
    disabled: status === "inactive",
  });
  await db.collection("users").doc(created.uid).set({
    uid: created.uid,
    name,
    email,
    role,
    linkedId: linkedId ?? "",
    status: status ?? "active",
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  });
  await db.collection("audit_logs").add({
    action: "create auth user",
    module: "users",
    recordId: created.uid,
    performedByUid: request.auth?.uid ?? "",
    performedByName: "",
    timestamp: admin.firestore.FieldValue.serverTimestamp(),
  });
  return {uid: created.uid};
});

async function updateOneLeaveBalance(ref: admin.firestore.DocumentReference, data: admin.firestore.DocumentData, now: Date): Promise<void> {
  const month = now.getMonth() + 1;
  const year = now.getFullYear();
  if (data.currentMonth === month && data.currentYear === year) return;
  let cycleMonthCount = Number(data.cycleMonthCount ?? 0) + 1;
  let availableLeaves = Number(data.availableLeaves ?? 0);
  const usedLeaves = Number(data.usedLeaves ?? 0);
  if (cycleMonthCount > 3) {
    cycleMonthCount = 1;
    availableLeaves = 1;
  } else {
    availableLeaves = Math.min(3, availableLeaves + 1);
  }
  const carriedForwardLeaves = Math.max(0, availableLeaves - 1);
  await ref.set({
    employeeId: data.employeeId ?? ref.id,
    employeeName: data.employeeName ?? "",
    currentMonth: month,
    currentYear: year,
    availableLeaves,
    usedLeaves,
    carriedForwardLeaves,
    cycleMonthCount,
    lastUpdatedAt: admin.firestore.FieldValue.serverTimestamp(),
    ...(cycleMonthCount === 1 ? {lastCycleResetAt: admin.firestore.FieldValue.serverTimestamp()} : {}),
  }, {merge: true});
}

async function runLeaveCycle(): Promise<number> {
  const now = new Date();
  const snap = await db.collection("leave_balances").get();
  const updates = snap.docs.map((doc) => updateOneLeaveBalance(doc.ref, doc.data(), now));
  await Promise.all(updates);
  return snap.size;
}

export const monthlyLeaveCycle = onSchedule("0 1 1 * *", async () => {
  await runLeaveCycle();
});

export const runMonthlyLeaveCycleNow = onCall(async (request) => {
  await assertAdmin(request.auth?.uid);
  const checked = await runLeaveCycle();
  return {checked};
});

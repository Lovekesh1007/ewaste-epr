-- CreateEnum
CREATE TYPE "UserRole" AS ENUM ('CITIZEN', 'COLLECTION_CENTER', 'RECYCLER', 'ORGANIZATION', 'ADMIN');

-- CreateEnum
CREATE TYPE "ApprovalStatus" AS ENUM ('PENDING', 'APPROVED', 'REJECTED', 'SUSPENDED');

-- CreateEnum
CREATE TYPE "PickupStatus" AS ENUM ('PENDING', 'ACCEPTED', 'REJECTED', 'SCHEDULED', 'ASSIGNED', 'IN_TRANSIT', 'COLLECTED', 'DELIVERED_TO_RECYCLER', 'CANCELLED');

-- CreateEnum
CREATE TYPE "RecyclingStatus" AS ENUM ('RECEIVED', 'IN_PROGRESS', 'VERIFIED', 'COMPLETED', 'REJECTED');

-- CreateEnum
CREATE TYPE "VerificationStatus" AS ENUM ('PENDING', 'VERIFIED', 'DISCREPANCY', 'REJECTED');

-- CreateEnum
CREATE TYPE "CreditTransactionType" AS ENUM ('ESTIMATED', 'VERIFIED');

-- CreateEnum
CREATE TYPE "CreditTransactionStatus" AS ENUM ('ESTIMATED', 'PENDING_APPROVAL', 'APPROVED', 'REJECTED', 'REVOKED');

-- CreateEnum
CREATE TYPE "DocumentType" AS ENUM ('PICKUP_PHOTO', 'WEIGHBRIDGE_SLIP', 'RECYCLING_CERTIFICATE', 'EPR_COMPLIANCE_REPORT', 'LICENSE_DOCUMENT', 'OTHER');

-- CreateEnum
CREATE TYPE "NotificationType" AS ENUM ('PICKUP_UPDATE', 'ASSIGNMENT', 'RECYCLING_UPDATE', 'CREDIT_UPDATE', 'APPROVAL_UPDATE', 'SYSTEM');

-- CreateTable
CREATE TABLE "User" (
    "id" TEXT NOT NULL,
    "email" TEXT NOT NULL,
    "passwordHash" TEXT NOT NULL,
    "fullName" TEXT NOT NULL,
    "phone" TEXT,
    "address" TEXT,
    "city" TEXT,
    "state" TEXT,
    "postalCode" TEXT,
    "role" "UserRole" NOT NULL DEFAULT 'CITIZEN',
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "emailVerified" BOOLEAN NOT NULL DEFAULT false,
    "resetTokenHash" TEXT,
    "resetTokenExpiresAt" TIMESTAMP(3),
    "lastLoginAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "User_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Organization" (
    "id" TEXT NOT NULL,
    "userId" TEXT NOT NULL,
    "companyName" TEXT NOT NULL,
    "registrationNumber" TEXT NOT NULL,
    "taxId" TEXT,
    "industryType" TEXT,
    "eprTargetKg" DECIMAL(12,3) NOT NULL DEFAULT 0,
    "contactEmail" TEXT NOT NULL,
    "contactPhone" TEXT,
    "address" TEXT NOT NULL,
    "city" TEXT NOT NULL,
    "state" TEXT NOT NULL,
    "postalCode" TEXT NOT NULL,
    "approvalStatus" "ApprovalStatus" NOT NULL DEFAULT 'PENDING',
    "approvedAt" TIMESTAMP(3),
    "approvedById" TEXT,
    "rejectionReason" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Organization_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "CollectionCenter" (
    "id" TEXT NOT NULL,
    "userId" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "licenseNumber" TEXT NOT NULL,
    "address" TEXT NOT NULL,
    "city" TEXT NOT NULL,
    "state" TEXT NOT NULL,
    "postalCode" TEXT NOT NULL,
    "latitude" DECIMAL(9,6),
    "longitude" DECIMAL(9,6),
    "capacityKg" DECIMAL(12,3) NOT NULL DEFAULT 1000,
    "operatingHours" TEXT,
    "contactPhone" TEXT NOT NULL,
    "contactEmail" TEXT NOT NULL,
    "approvalStatus" "ApprovalStatus" NOT NULL DEFAULT 'PENDING',
    "approvedAt" TIMESTAMP(3),
    "approvedById" TEXT,
    "rejectionReason" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "CollectionCenter_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Recycler" (
    "id" TEXT NOT NULL,
    "userId" TEXT NOT NULL,
    "facilityName" TEXT NOT NULL,
    "certificationNumber" TEXT NOT NULL,
    "address" TEXT NOT NULL,
    "city" TEXT NOT NULL,
    "state" TEXT NOT NULL,
    "postalCode" TEXT NOT NULL,
    "processingCapacityKg" DECIMAL(12,3) NOT NULL DEFAULT 5000,
    "acceptedCategories" TEXT[] DEFAULT ARRAY[]::TEXT[],
    "contactPhone" TEXT NOT NULL,
    "contactEmail" TEXT NOT NULL,
    "approvalStatus" "ApprovalStatus" NOT NULL DEFAULT 'PENDING',
    "approvedAt" TIMESTAMP(3),
    "approvedById" TEXT,
    "rejectionReason" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Recycler_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "EWasteCategory" (
    "id" TEXT NOT NULL,
    "code" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "description" TEXT,
    "hazardousLevel" TEXT NOT NULL DEFAULT 'MODERATE',
    "handlingNotes" TEXT,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "EWasteCategory_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "PickupRequest" (
    "id" TEXT NOT NULL,
    "trackingCode" TEXT NOT NULL,
    "citizenId" TEXT NOT NULL,
    "organizationId" TEXT,
    "collectionCenterId" TEXT,
    "categoryId" TEXT NOT NULL,
    "itemDescription" TEXT NOT NULL,
    "estimatedWeightKg" DECIMAL(10,3) NOT NULL,
    "actualWeightKg" DECIMAL(10,3),
    "quantity" INTEGER NOT NULL DEFAULT 1,
    "pickupAddress" TEXT NOT NULL,
    "city" TEXT NOT NULL,
    "state" TEXT NOT NULL,
    "postalCode" TEXT NOT NULL,
    "preferredDate" TIMESTAMP(3),
    "scheduledDate" TIMESTAMP(3),
    "status" "PickupStatus" NOT NULL DEFAULT 'PENDING',
    "rejectionReason" TEXT,
    "notes" TEXT,
    "collectedAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "PickupRequest_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "PickupAssignment" (
    "id" TEXT NOT NULL,
    "pickupRequestId" TEXT NOT NULL,
    "staffUserId" TEXT,
    "staffName" TEXT NOT NULL,
    "staffPhone" TEXT NOT NULL,
    "vehicleNumber" TEXT,
    "assignedById" TEXT NOT NULL,
    "assignedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "completedAt" TIMESTAMP(3),
    "notes" TEXT,
    "isActive" BOOLEAN NOT NULL DEFAULT true,

    CONSTRAINT "PickupAssignment_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "PickupStatusHistory" (
    "id" TEXT NOT NULL,
    "pickupRequestId" TEXT NOT NULL,
    "fromStatus" "PickupStatus",
    "toStatus" "PickupStatus" NOT NULL,
    "changedById" TEXT NOT NULL,
    "reason" TEXT,
    "metadata" JSONB,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "PickupStatusHistory_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "RecyclingRecord" (
    "id" TEXT NOT NULL,
    "batchCode" TEXT NOT NULL,
    "pickupRequestId" TEXT NOT NULL,
    "recyclerId" TEXT NOT NULL,
    "collectionCenterId" TEXT,
    "categoryId" TEXT NOT NULL,
    "receivedWeightKg" DECIMAL(10,3) NOT NULL,
    "processedWeightKg" DECIMAL(10,3),
    "recoveredMaterialKg" DECIMAL(10,3),
    "residueWeightKg" DECIMAL(10,3),
    "recyclingMethod" TEXT,
    "status" "RecyclingStatus" NOT NULL DEFAULT 'RECEIVED',
    "isEligibleForEPR" BOOLEAN NOT NULL DEFAULT false,
    "receivedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "completedAt" TIMESTAMP(3),
    "notes" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "RecyclingRecord_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "WeightVerification" (
    "id" TEXT NOT NULL,
    "recyclingRecordId" TEXT NOT NULL,
    "expectedWeightKg" DECIMAL(10,3) NOT NULL,
    "verifiedWeightKg" DECIMAL(10,3) NOT NULL,
    "varianceKg" DECIMAL(10,3) NOT NULL,
    "variancePercent" DECIMAL(6,2) NOT NULL,
    "verificationStatus" "VerificationStatus" NOT NULL DEFAULT 'PENDING',
    "weighbridgeRef" TEXT,
    "verifiedById" TEXT NOT NULL,
    "verifiedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "notes" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "WeightVerification_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "EPRCreditRule" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "categoryId" TEXT NOT NULL,
    "creditsPerKg" DECIMAL(10,4) NOT NULL,
    "minVerifiedWeightKg" DECIMAL(10,3) NOT NULL DEFAULT 0.1,
    "recoveryBonusFactor" DECIMAL(5,3) NOT NULL DEFAULT 1.0,
    "description" TEXT,
    "isConfigurableNote" TEXT NOT NULL DEFAULT 'Configurable platform rule — not an official government mandate.',
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "effectiveFrom" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "effectiveTo" TIMESTAMP(3),
    "createdById" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "EPRCreditRule_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "EPRCreditTransaction" (
    "id" TEXT NOT NULL,
    "transactionCode" TEXT NOT NULL,
    "recyclingRecordId" TEXT NOT NULL,
    "organizationId" TEXT NOT NULL,
    "ruleId" TEXT NOT NULL,
    "transactionType" "CreditTransactionType" NOT NULL,
    "status" "CreditTransactionStatus" NOT NULL DEFAULT 'PENDING_APPROVAL',
    "eligibleWeightKg" DECIMAL(10,3) NOT NULL,
    "creditsEarned" DECIMAL(12,4) NOT NULL,
    "calculationNotes" TEXT,
    "approvedById" TEXT,
    "approvedAt" TIMESTAMP(3),
    "rejectionReason" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "EPRCreditTransaction_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Document" (
    "id" TEXT NOT NULL,
    "fileName" TEXT NOT NULL,
    "originalName" TEXT NOT NULL,
    "mimeType" TEXT NOT NULL,
    "fileSizeBytes" INTEGER NOT NULL,
    "storagePath" TEXT NOT NULL,
    "documentType" "DocumentType" NOT NULL DEFAULT 'OTHER',
    "uploadedById" TEXT NOT NULL,
    "pickupRequestId" TEXT,
    "recyclingRecordId" TEXT,
    "organizationId" TEXT,
    "collectionCenterId" TEXT,
    "recyclerId" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "Document_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Notification" (
    "id" TEXT NOT NULL,
    "userId" TEXT NOT NULL,
    "type" "NotificationType" NOT NULL DEFAULT 'SYSTEM',
    "title" TEXT NOT NULL,
    "message" TEXT NOT NULL,
    "link" TEXT,
    "metadata" JSONB,
    "isRead" BOOLEAN NOT NULL DEFAULT false,
    "readAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "Notification_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "AuditLog" (
    "id" TEXT NOT NULL,
    "actorId" TEXT,
    "actorRole" "UserRole",
    "action" TEXT NOT NULL,
    "entityType" TEXT NOT NULL,
    "entityId" TEXT,
    "details" JSONB,
    "ipAddress" TEXT,
    "userAgent" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "AuditLog_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "PlatformSetting" (
    "key" TEXT NOT NULL,
    "value" JSONB NOT NULL,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "PlatformSetting_pkey" PRIMARY KEY ("key")
);

-- CreateTable
CREATE TABLE "CreditAdjustment" (
    "id" TEXT NOT NULL,
    "userId" TEXT NOT NULL,
    "credits" DECIMAL(12,4) NOT NULL,
    "reason" TEXT NOT NULL,
    "createdById" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "CreditAdjustment_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "ContactMessage" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "email" TEXT NOT NULL,
    "subject" TEXT NOT NULL,
    "message" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "ContactMessage_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "User_email_key" ON "User"("email");

-- CreateIndex
CREATE INDEX "User_role_idx" ON "User"("role");

-- CreateIndex
CREATE INDEX "User_isActive_idx" ON "User"("isActive");

-- CreateIndex
CREATE INDEX "User_resetTokenHash_idx" ON "User"("resetTokenHash");

-- CreateIndex
CREATE UNIQUE INDEX "Organization_userId_key" ON "Organization"("userId");

-- CreateIndex
CREATE UNIQUE INDEX "Organization_registrationNumber_key" ON "Organization"("registrationNumber");

-- CreateIndex
CREATE INDEX "Organization_approvalStatus_idx" ON "Organization"("approvalStatus");

-- CreateIndex
CREATE INDEX "Organization_companyName_idx" ON "Organization"("companyName");

-- CreateIndex
CREATE UNIQUE INDEX "CollectionCenter_userId_key" ON "CollectionCenter"("userId");

-- CreateIndex
CREATE UNIQUE INDEX "CollectionCenter_licenseNumber_key" ON "CollectionCenter"("licenseNumber");

-- CreateIndex
CREATE INDEX "CollectionCenter_approvalStatus_idx" ON "CollectionCenter"("approvalStatus");

-- CreateIndex
CREATE INDEX "CollectionCenter_city_state_idx" ON "CollectionCenter"("city", "state");

-- CreateIndex
CREATE UNIQUE INDEX "Recycler_userId_key" ON "Recycler"("userId");

-- CreateIndex
CREATE UNIQUE INDEX "Recycler_certificationNumber_key" ON "Recycler"("certificationNumber");

-- CreateIndex
CREATE INDEX "Recycler_approvalStatus_idx" ON "Recycler"("approvalStatus");

-- CreateIndex
CREATE INDEX "Recycler_city_state_idx" ON "Recycler"("city", "state");

-- CreateIndex
CREATE UNIQUE INDEX "EWasteCategory_code_key" ON "EWasteCategory"("code");

-- CreateIndex
CREATE UNIQUE INDEX "EWasteCategory_name_key" ON "EWasteCategory"("name");

-- CreateIndex
CREATE INDEX "EWasteCategory_isActive_idx" ON "EWasteCategory"("isActive");

-- CreateIndex
CREATE UNIQUE INDEX "PickupRequest_trackingCode_key" ON "PickupRequest"("trackingCode");

-- CreateIndex
CREATE INDEX "PickupRequest_citizenId_idx" ON "PickupRequest"("citizenId");

-- CreateIndex
CREATE INDEX "PickupRequest_organizationId_idx" ON "PickupRequest"("organizationId");

-- CreateIndex
CREATE INDEX "PickupRequest_collectionCenterId_idx" ON "PickupRequest"("collectionCenterId");

-- CreateIndex
CREATE INDEX "PickupRequest_categoryId_idx" ON "PickupRequest"("categoryId");

-- CreateIndex
CREATE INDEX "PickupRequest_status_idx" ON "PickupRequest"("status");

-- CreateIndex
CREATE INDEX "PickupRequest_createdAt_idx" ON "PickupRequest"("createdAt");

-- CreateIndex
CREATE INDEX "PickupAssignment_pickupRequestId_idx" ON "PickupAssignment"("pickupRequestId");

-- CreateIndex
CREATE INDEX "PickupAssignment_staffUserId_idx" ON "PickupAssignment"("staffUserId");

-- CreateIndex
CREATE INDEX "PickupAssignment_isActive_idx" ON "PickupAssignment"("isActive");

-- CreateIndex
CREATE INDEX "PickupStatusHistory_pickupRequestId_idx" ON "PickupStatusHistory"("pickupRequestId");

-- CreateIndex
CREATE INDEX "PickupStatusHistory_createdAt_idx" ON "PickupStatusHistory"("createdAt");

-- CreateIndex
CREATE UNIQUE INDEX "RecyclingRecord_batchCode_key" ON "RecyclingRecord"("batchCode");

-- CreateIndex
CREATE INDEX "RecyclingRecord_pickupRequestId_idx" ON "RecyclingRecord"("pickupRequestId");

-- CreateIndex
CREATE INDEX "RecyclingRecord_recyclerId_idx" ON "RecyclingRecord"("recyclerId");

-- CreateIndex
CREATE INDEX "RecyclingRecord_categoryId_idx" ON "RecyclingRecord"("categoryId");

-- CreateIndex
CREATE INDEX "RecyclingRecord_status_idx" ON "RecyclingRecord"("status");

-- CreateIndex
CREATE INDEX "RecyclingRecord_isEligibleForEPR_idx" ON "RecyclingRecord"("isEligibleForEPR");

-- CreateIndex
CREATE UNIQUE INDEX "WeightVerification_recyclingRecordId_key" ON "WeightVerification"("recyclingRecordId");

-- CreateIndex
CREATE INDEX "WeightVerification_verificationStatus_idx" ON "WeightVerification"("verificationStatus");

-- CreateIndex
CREATE INDEX "WeightVerification_verifiedById_idx" ON "WeightVerification"("verifiedById");

-- CreateIndex
CREATE INDEX "EPRCreditRule_categoryId_isActive_idx" ON "EPRCreditRule"("categoryId", "isActive");

-- CreateIndex
CREATE INDEX "EPRCreditRule_effectiveFrom_effectiveTo_idx" ON "EPRCreditRule"("effectiveFrom", "effectiveTo");

-- CreateIndex
CREATE UNIQUE INDEX "EPRCreditTransaction_transactionCode_key" ON "EPRCreditTransaction"("transactionCode");

-- CreateIndex
CREATE INDEX "EPRCreditTransaction_organizationId_idx" ON "EPRCreditTransaction"("organizationId");

-- CreateIndex
CREATE INDEX "EPRCreditTransaction_status_idx" ON "EPRCreditTransaction"("status");

-- CreateIndex
CREATE INDEX "EPRCreditTransaction_transactionType_idx" ON "EPRCreditTransaction"("transactionType");

-- CreateIndex
CREATE INDEX "EPRCreditTransaction_createdAt_idx" ON "EPRCreditTransaction"("createdAt");

-- CreateIndex
CREATE UNIQUE INDEX "EPRCreditTransaction_recyclingRecordId_transactionType_key" ON "EPRCreditTransaction"("recyclingRecordId", "transactionType");

-- CreateIndex
CREATE INDEX "Document_uploadedById_idx" ON "Document"("uploadedById");

-- CreateIndex
CREATE INDEX "Document_pickupRequestId_idx" ON "Document"("pickupRequestId");

-- CreateIndex
CREATE INDEX "Document_recyclingRecordId_idx" ON "Document"("recyclingRecordId");

-- CreateIndex
CREATE INDEX "Document_documentType_idx" ON "Document"("documentType");

-- CreateIndex
CREATE INDEX "Notification_userId_isRead_idx" ON "Notification"("userId", "isRead");

-- CreateIndex
CREATE INDEX "Notification_createdAt_idx" ON "Notification"("createdAt");

-- CreateIndex
CREATE INDEX "AuditLog_actorId_idx" ON "AuditLog"("actorId");

-- CreateIndex
CREATE INDEX "AuditLog_action_idx" ON "AuditLog"("action");

-- CreateIndex
CREATE INDEX "AuditLog_entityType_entityId_idx" ON "AuditLog"("entityType", "entityId");

-- CreateIndex
CREATE INDEX "AuditLog_createdAt_idx" ON "AuditLog"("createdAt");

-- CreateIndex
CREATE INDEX "CreditAdjustment_userId_idx" ON "CreditAdjustment"("userId");

-- CreateIndex
CREATE INDEX "CreditAdjustment_createdAt_idx" ON "CreditAdjustment"("createdAt");

-- CreateIndex
CREATE INDEX "ContactMessage_createdAt_idx" ON "ContactMessage"("createdAt");

-- AddForeignKey
ALTER TABLE "Organization" ADD CONSTRAINT "Organization_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "CollectionCenter" ADD CONSTRAINT "CollectionCenter_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Recycler" ADD CONSTRAINT "Recycler_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PickupRequest" ADD CONSTRAINT "PickupRequest_citizenId_fkey" FOREIGN KEY ("citizenId") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PickupRequest" ADD CONSTRAINT "PickupRequest_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES "Organization"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PickupRequest" ADD CONSTRAINT "PickupRequest_collectionCenterId_fkey" FOREIGN KEY ("collectionCenterId") REFERENCES "CollectionCenter"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PickupRequest" ADD CONSTRAINT "PickupRequest_categoryId_fkey" FOREIGN KEY ("categoryId") REFERENCES "EWasteCategory"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PickupAssignment" ADD CONSTRAINT "PickupAssignment_pickupRequestId_fkey" FOREIGN KEY ("pickupRequestId") REFERENCES "PickupRequest"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PickupAssignment" ADD CONSTRAINT "PickupAssignment_staffUserId_fkey" FOREIGN KEY ("staffUserId") REFERENCES "User"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PickupAssignment" ADD CONSTRAINT "PickupAssignment_assignedById_fkey" FOREIGN KEY ("assignedById") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PickupStatusHistory" ADD CONSTRAINT "PickupStatusHistory_pickupRequestId_fkey" FOREIGN KEY ("pickupRequestId") REFERENCES "PickupRequest"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "PickupStatusHistory" ADD CONSTRAINT "PickupStatusHistory_changedById_fkey" FOREIGN KEY ("changedById") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "RecyclingRecord" ADD CONSTRAINT "RecyclingRecord_pickupRequestId_fkey" FOREIGN KEY ("pickupRequestId") REFERENCES "PickupRequest"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "RecyclingRecord" ADD CONSTRAINT "RecyclingRecord_recyclerId_fkey" FOREIGN KEY ("recyclerId") REFERENCES "Recycler"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "RecyclingRecord" ADD CONSTRAINT "RecyclingRecord_collectionCenterId_fkey" FOREIGN KEY ("collectionCenterId") REFERENCES "CollectionCenter"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "RecyclingRecord" ADD CONSTRAINT "RecyclingRecord_categoryId_fkey" FOREIGN KEY ("categoryId") REFERENCES "EWasteCategory"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "WeightVerification" ADD CONSTRAINT "WeightVerification_recyclingRecordId_fkey" FOREIGN KEY ("recyclingRecordId") REFERENCES "RecyclingRecord"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "WeightVerification" ADD CONSTRAINT "WeightVerification_verifiedById_fkey" FOREIGN KEY ("verifiedById") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "EPRCreditRule" ADD CONSTRAINT "EPRCreditRule_categoryId_fkey" FOREIGN KEY ("categoryId") REFERENCES "EWasteCategory"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "EPRCreditTransaction" ADD CONSTRAINT "EPRCreditTransaction_recyclingRecordId_fkey" FOREIGN KEY ("recyclingRecordId") REFERENCES "RecyclingRecord"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "EPRCreditTransaction" ADD CONSTRAINT "EPRCreditTransaction_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES "Organization"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "EPRCreditTransaction" ADD CONSTRAINT "EPRCreditTransaction_ruleId_fkey" FOREIGN KEY ("ruleId") REFERENCES "EPRCreditRule"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "EPRCreditTransaction" ADD CONSTRAINT "EPRCreditTransaction_approvedById_fkey" FOREIGN KEY ("approvedById") REFERENCES "User"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Document" ADD CONSTRAINT "Document_uploadedById_fkey" FOREIGN KEY ("uploadedById") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Document" ADD CONSTRAINT "Document_pickupRequestId_fkey" FOREIGN KEY ("pickupRequestId") REFERENCES "PickupRequest"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Document" ADD CONSTRAINT "Document_recyclingRecordId_fkey" FOREIGN KEY ("recyclingRecordId") REFERENCES "RecyclingRecord"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Document" ADD CONSTRAINT "Document_organizationId_fkey" FOREIGN KEY ("organizationId") REFERENCES "Organization"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Document" ADD CONSTRAINT "Document_collectionCenterId_fkey" FOREIGN KEY ("collectionCenterId") REFERENCES "CollectionCenter"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Document" ADD CONSTRAINT "Document_recyclerId_fkey" FOREIGN KEY ("recyclerId") REFERENCES "Recycler"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Notification" ADD CONSTRAINT "Notification_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "AuditLog" ADD CONSTRAINT "AuditLog_actorId_fkey" FOREIGN KEY ("actorId") REFERENCES "User"("id") ON DELETE SET NULL ON UPDATE CASCADE;

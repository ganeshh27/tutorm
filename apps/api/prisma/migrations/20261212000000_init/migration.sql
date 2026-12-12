CREATE TYPE "TenantStatus" AS ENUM ('ACTIVE', 'SUSPENDED', 'PENDING');
CREATE TYPE "TenantRole" AS ENUM ('PLATFORM_ADMIN', 'TENANT_OWNER', 'INSTITUTE_ADMIN', 'BRANCH_ADMIN', 'TEACHER', 'STUDENT', 'PARENT');
CREATE TYPE "MembershipStatus" AS ENUM ('INVITED', 'ACTIVE', 'SUSPENDED');

CREATE TABLE "Tenant" (
 "id" UUID NOT NULL, "name" VARCHAR(160) NOT NULL, "slug" VARCHAR(80) NOT NULL,
 "status" "TenantStatus" NOT NULL DEFAULT 'ACTIVE',
 "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
 "updatedAt" TIMESTAMPTZ(3) NOT NULL,
 CONSTRAINT "Tenant_pkey" PRIMARY KEY ("id")
);
CREATE TABLE "User" (
 "id" UUID NOT NULL, "email" VARCHAR(320) NOT NULL, "displayName" VARCHAR(160) NOT NULL,
 "passwordHash" TEXT, "isActive" BOOLEAN NOT NULL DEFAULT true,
 "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
 "updatedAt" TIMESTAMPTZ(3) NOT NULL,
 CONSTRAINT "User_pkey" PRIMARY KEY ("id")
);
CREATE TABLE "Membership" (
 "id" UUID NOT NULL, "tenantId" UUID NOT NULL, "userId" UUID NOT NULL,
 "role" "TenantRole" NOT NULL, "status" "MembershipStatus" NOT NULL DEFAULT 'INVITED',
 "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
 "updatedAt" TIMESTAMPTZ(3) NOT NULL,
 CONSTRAINT "Membership_pkey" PRIMARY KEY ("id")
);
CREATE TABLE "Branch" (
 "id" UUID NOT NULL, "tenantId" UUID NOT NULL, "name" VARCHAR(160) NOT NULL,
 "code" VARCHAR(50) NOT NULL, "isActive" BOOLEAN NOT NULL DEFAULT true,
 "createdAt" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
 "updatedAt" TIMESTAMPTZ(3) NOT NULL,
 CONSTRAINT "Branch_pkey" PRIMARY KEY ("id")
);

CREATE UNIQUE INDEX "Tenant_slug_key" ON "Tenant"("slug");
CREATE INDEX "Tenant_status_createdAt_idx" ON "Tenant"("status","createdAt");
CREATE UNIQUE INDEX "User_email_key" ON "User"("email");
CREATE UNIQUE INDEX "Membership_tenantId_userId_key" ON "Membership"("tenantId","userId");
CREATE INDEX "Membership_userId_status_idx" ON "Membership"("userId","status");
CREATE INDEX "Membership_tenantId_status_role_idx" ON "Membership"("tenantId","status","role");
CREATE UNIQUE INDEX "Branch_tenantId_code_key" ON "Branch"("tenantId","code");
CREATE INDEX "Branch_tenantId_name_idx" ON "Branch"("tenantId","name");

ALTER TABLE "Membership" ADD CONSTRAINT "Membership_tenantId_fkey"
 FOREIGN KEY ("tenantId") REFERENCES "Tenant"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "Membership" ADD CONSTRAINT "Membership_userId_fkey"
 FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "Branch" ADD CONSTRAINT "Branch_tenantId_fkey"
 FOREIGN KEY ("tenantId") REFERENCES "Tenant"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- Context is transaction-local; an unset context matches no rows.
ALTER TABLE "Membership" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "Membership" FORCE ROW LEVEL SECURITY;
CREATE POLICY "Membership_tenant_isolation" ON "Membership"
 USING ("tenantId" = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
 WITH CHECK ("tenantId" = NULLIF(current_setting('app.tenant_id', true), '')::uuid);

ALTER TABLE "Branch" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "Branch" FORCE ROW LEVEL SECURITY;
CREATE POLICY "Branch_tenant_isolation" ON "Branch"
 USING ("tenantId" = NULLIF(current_setting('app.tenant_id', true), '')::uuid)
 WITH CHECK ("tenantId" = NULLIF(current_setting('app.tenant_id', true), '')::uuid);

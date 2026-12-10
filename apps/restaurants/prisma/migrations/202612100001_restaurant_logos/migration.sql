CREATE TABLE "RestaurantLogo" (
  "id" TEXT NOT NULL,
  "ownerId" TEXT NOT NULL,
  "objectKey" TEXT NOT NULL,
  "bytes" INTEGER NOT NULL,
  "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT "RestaurantLogo_pkey" PRIMARY KEY ("id")
);
CREATE UNIQUE INDEX "RestaurantLogo_objectKey_key" ON "RestaurantLogo"("objectKey");
CREATE INDEX "RestaurantLogo_ownerId_createdAt_idx" ON "RestaurantLogo"("ownerId", "createdAt");
ALTER TABLE "Restaurant" ADD COLUMN "logoId" TEXT;
CREATE UNIQUE INDEX "Restaurant_logoId_key" ON "Restaurant"("logoId");
ALTER TABLE "Restaurant" ADD CONSTRAINT "Restaurant_logoId_fkey" FOREIGN KEY ("logoId") REFERENCES "RestaurantLogo"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

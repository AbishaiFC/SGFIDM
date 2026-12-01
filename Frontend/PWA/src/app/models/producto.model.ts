export interface Product {
  code: string; // PROD-XXX, immutable
  name: string;
  barcode?: string;
  category?: string; // CAT-XXX
  description?: string; // Optional description (PROD-02)
  salePrice: number;
  acquisitionCost?: number;
  minStock?: number;
  currentStock: number;
  unitOfMeasure?: string;
  active: boolean;
  createdAt: Date;
  updatedAt?: Date;
}

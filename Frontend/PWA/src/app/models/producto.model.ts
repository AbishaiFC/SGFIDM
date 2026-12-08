export interface Producto {
  code: string; // PROD-XXX, inmutable
  name: string;
  codeBarras?: string;
  categoria?: string; // CAT-XXX
  description?: string; // Descripción opcional (PROD-02)
  precioVenta: number;
  costoAdquisicion?: number;
  stockMinimo?: number;
  stockActual: number;
  unidadMedida?: string;
  activo: boolean;
  fechaCreacion: Date;
  fechaActualizacion?: Date;
}

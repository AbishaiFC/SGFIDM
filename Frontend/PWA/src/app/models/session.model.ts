export interface Session {
  id: string; // SES-XXX
  empleadocode: string; // EMP-XXX
  rol: string;
  activeBranch: string; // SUC-XXX
  inicio: Date;
  expiracion: Date;
  activa: boolean;
}

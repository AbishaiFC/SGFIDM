export interface User {
  code: string; // EMP-XXX, inmutable
  name: string;
  rol: 'Administrador' | 'Cajero' | 'Almacenista' | 'Supervisor' | string;
  email?: string;
  phone?: string;
  branches: string[]; // codes SUC-XXX
  cuentaBloqueada: boolean;
  intentosFallidos: number;
}

export interface User {
  code: string; // EMP-XXX, immutable
  name: string;
  role: 'Administrador' | 'Cajero' | 'Almacenista' | 'Supervisor' | string;
  email?: string;
  phone?: string;
  branches: string[]; // codes SUC-XXX
  accountBlocked: boolean;
  failedAttempts: number;
}

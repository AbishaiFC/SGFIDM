export interface Session {
  id: string; // SES-XXX
  employeeCode: string; // EMP-XXX
  role: string;
  activeBranch: string; // SUC-XXX
  start: Date;
  expiration: Date;
  active: boolean;
}

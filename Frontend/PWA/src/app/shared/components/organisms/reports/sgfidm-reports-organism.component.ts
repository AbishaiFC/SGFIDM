import { Component, input, output } from '@angular/core';
import { CommonModule } from '@angular/common';
import { SgfidmPanelCardComponent } from '../../molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmIndicatorCardComponent } from '../../molecules/indicator-card/sgfidm-indicator-card.component';
import { SgfidmButtonComponent } from '../../molecules/../atoms/button/sgfidm-button.component';


export interface ReportDTO {
  id: string;
  name: string;
  description: string;
  exportadores?: Array<'xlsx' | 'csv'>;
}

@Component({
  selector: 'sgfidm-reports-organism',
  standalone: true,
  imports: [CommonModule, SgfidmPanelCardComponent, SgfidmIndicatorCardComponent, SgfidmButtonComponent],
  templateUrl: './sgfidm-reports-organism.component.html',
  styleUrl: './sgfidm-reports-organism.component.scss',
})
export class SgfidmReportesOrganismComponent {
  reports = input<ReportDTO[]>([]);
  action = output<{ reporte: ReportDTO; type: 'consultar' | 'exportar' | 'xlsx' | 'csv' }>();

  get totalReports(): string {
    return String(this.reports().length);
  }

  get reportsXlsx(): ReportDTO[] {
    return this.reports().filter((r) => (r.exportadores ?? []).includes('xlsx'));
  }

  get xlsxCount(): string {
    return String(this.reportsXlsx.length);
  }
}


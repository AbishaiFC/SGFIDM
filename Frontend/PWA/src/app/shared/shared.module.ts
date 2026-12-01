import { NgModule } from '@angular/core';
import { CommonModule } from '@angular/common';
import {
  MatButtonModule,
  MatIconButton,
} from '@angular/material/button';
import { MatIconModule } from '@angular/material/icon';
import { MatToolbarModule } from '@angular/material/toolbar';
import { MatSidenavModule } from '@angular/material/sidenav';
import { MatListModule } from '@angular/material/list';
import { MatFormFieldModule } from '@angular/material/form-field';
import { MatInputModule } from '@angular/material/input';
import { MatSelectModule } from '@angular/material/select';
import { MatCheckboxModule } from '@angular/material/checkbox';
import { MatRadioModule } from '@angular/material/radio';
import { MatSlideToggleModule } from '@angular/material/slide-toggle';
import { MatChipsModule } from '@angular/material/chips';
import { MatTabsModule } from '@angular/material/tabs';
import { MatDialogModule } from '@angular/material/dialog';
import { MatSnackBarModule } from '@angular/material/snack-bar';
import { MatProgressBarModule } from '@angular/material/progress-bar';
import { MatProgressSpinnerModule } from '@angular/material/progress-spinner';
import { MatBadgeModule } from '@angular/material/badge';
import { MatMenuModule } from '@angular/material/menu';
import { MatTooltipModule } from '@angular/material/tooltip';
import { MatDividerModule } from '@angular/material/divider';
import { MatCardModule } from '@angular/material/card';
// SGFIDM Atoms - action and input
import { SgfidmButtonComponent } from './components/atoms/button/sgfidm-button.component';
import { SgfidmIconButtonComponent } from './components/atoms/icon-button/sgfidm-icon-button.component';
import { SgfidmTextFieldComponent } from './components/atoms/text-field/sgfidm-text-field.component';
// SGFIDM Atoms - boolean selection
import { SgfidmCheckboxComponent } from './components/atoms/checkbox/sgfidm-checkbox.component';
// SGFIDM Atoms - option selection
import { SgfidmRadioComponent } from './components/atoms/radio/sgfidm-radio.component';
// SGFIDM Atoms - toggle
import { SgfidmSwitchComponent } from './components/atoms/switch/sgfidm-switch.component';
// SGFIDM Atoms - label
import { SgfidmChipComponent } from './components/atoms/chip/sgfidm-chip.component';
// SGFIDM Atoms - numeric indicator
import { SgfidmBadgeComponent } from './components/atoms/badge/sgfidm-badge.component';
// SGFIDM Atoms - visual identity
import { SgfidmAvatarComponent } from './components/atoms/avatar/sgfidm-avatar.component';
// SGFIDM Atoms - visual separator
import { SgfidmDividerComponent } from './components/atoms/divider/sgfidm-divider.component';
// SGFIDM Atoms - tab navigation
import { SgfidmTabsComponent } from './components/atoms/tabs/sgfidm-tabs.component';
// SGFIDM Atoms - contextual info
import { SgfidmTooltipComponent } from './components/atoms/tooltip/sgfidm-tooltip.component';
// SGFIDM Atoms - loading state
import { SgfidmProgressComponent } from './components/atoms/progress/sgfidm-progress.component';
// SGFIDM Atoms - PIN entry
import { SgfidmPinInputComponent } from './components/atoms/pin-input/sgfidm-pin-input.component';
// SGFIDM Molecules
import { SgfidmFormFieldComponent } from './components/molecules/form-field/sgfidm-form-field.component';
import { SgfidmPasswordFieldComponent } from './components/molecules/password-field/sgfidm-password-field.component';
import { SgfidmPinFieldComponent } from './components/molecules/pin-field/sgfidm-pin-field.component';
import { SgfidmAuthCardComponent } from './components/molecules/auth-card/sgfidm-auth-card.component';
import { SgfidmEmptyStateComponent } from './components/molecules/empty-state/sgfidm-empty-state.component';
import { SgfidmIndicatorCardComponent } from './components/molecules/indicator-card/sgfidm-indicator-card.component';
import { SgfidmPanelCardComponent } from './components/molecules/panel-card/sgfidm-panel-card.component';
import { SgfidmSegmentedButtonComponent } from './components/molecules/segmented-button/sgfidm-segmented-button.component';
import { SgfidmSelectComponent } from './components/molecules/select/sgfidm-select.component';
import { SgfidmSidebarItemComponent } from './components/molecules/sidebar-item/sgfidm-sidebar-item.component';
import { SgfidmDropdownItemComponent } from './components/molecules/dropdown-item/sgfidm-dropdown-item.component';
import { SgfidmSearchBarComponent } from './components/molecules/search-bar/sgfidm-search-bar.component';
import { SgfidmPaginationComponent } from './components/molecules/pagination/sgfidm-pagination.component';
import { SgfidmTableComponent } from './components/molecules/table/sgfidm-table.component';
import { SgfidmWidgetComponent } from './components/molecules/widget/sgfidm-widget.component';
import { SgfidmTicketComponent } from './components/molecules/ticket/sgfidm-ticket.component';
import { SgfidmDialogComponent } from './components/molecules/dialog/sgfidm-dialog.component';
import { SgfidmNotificationComponent } from './components/molecules/notification/sgfidm-notification.component';
import { SgfidmTopBarComponent } from './components/molecules/top-bar/sgfidm-top-bar.component';
/**
 * SharedModule: centralizes Angular Material and SGFIDM component imports/exports.
 * Feature modules import SharedModule instead of importing Material directly.
 */
@NgModule({
  imports: [
    CommonModule,
    MatButtonModule,
    MatIconButton,
    MatIconModule,
    MatToolbarModule,
    MatSidenavModule,
    MatListModule,
    MatFormFieldModule,
    MatInputModule,
    MatSelectModule,
    MatCheckboxModule,
    MatRadioModule,
    MatSlideToggleModule,
    MatChipsModule,
    MatTabsModule,
    MatDialogModule,
    MatSnackBarModule,
    MatProgressBarModule,
    MatProgressSpinnerModule,
    MatBadgeModule,
    MatMenuModule,
    MatTooltipModule,
    MatDividerModule,
    MatCardModule,
    // SGFIDM Atoms - action and input
    SgfidmButtonComponent,
    SgfidmIconButtonComponent,
    SgfidmTextFieldComponent,
    // SGFIDM Atoms - boolean selection
    SgfidmCheckboxComponent,
    // SGFIDM Atoms - option selection
    SgfidmRadioComponent,
    // SGFIDM Atoms - toggle
    SgfidmSwitchComponent,
    // SGFIDM Atoms - label
    SgfidmChipComponent,
    // SGFIDM Atoms - numeric indicator
    SgfidmBadgeComponent,
    // SGFIDM Atoms - visual identity
    SgfidmAvatarComponent,
    // SGFIDM Atoms - visual separator
    SgfidmDividerComponent,
    // SGFIDM Atoms - tab navigation
    SgfidmTabsComponent,
    // SGFIDM Atoms - contextual info
    SgfidmTooltipComponent,
    // SGFIDM Atoms - loading state
    SgfidmProgressComponent,
    // SGFIDM Atoms - PIN entry
    SgfidmPinInputComponent,
    // SGFIDM Molecules
    SgfidmFormFieldComponent,
    SgfidmPasswordFieldComponent,
    SgfidmPinFieldComponent,
    SgfidmAuthCardComponent,
    SgfidmEmptyStateComponent,
    SgfidmIndicatorCardComponent,
    SgfidmPanelCardComponent,
    SgfidmSegmentedButtonComponent,
    SgfidmSelectComponent,
    SgfidmSidebarItemComponent,
    SgfidmDropdownItemComponent,
    SgfidmSearchBarComponent,
    SgfidmPaginationComponent,
    SgfidmTableComponent,
    SgfidmWidgetComponent,
    SgfidmTicketComponent,
    SgfidmDialogComponent,
    SgfidmNotificationComponent,
    SgfidmTopBarComponent,
  ],
  exports: [
    CommonModule,
    MatButtonModule,
    MatIconButton,
    MatIconModule,
    MatToolbarModule,
    MatSidenavModule,
    MatListModule,
    MatFormFieldModule,
    MatInputModule,
    MatSelectModule,
    MatCheckboxModule,
    MatRadioModule,
    MatSlideToggleModule,
    MatChipsModule,
    MatTabsModule,
    MatDialogModule,
    MatSnackBarModule,
    MatProgressBarModule,
    MatProgressSpinnerModule,
    MatBadgeModule,
    MatMenuModule,
    MatTooltipModule,
    MatDividerModule,
    MatCardModule,
    // SGFIDM Atoms - action and input
    SgfidmButtonComponent,
    SgfidmIconButtonComponent,
    SgfidmTextFieldComponent,
    // SGFIDM Atoms - boolean selection
    SgfidmCheckboxComponent,
    // SGFIDM Atoms - option selection
    SgfidmRadioComponent,
    // SGFIDM Atoms - toggle
    SgfidmSwitchComponent,
    // SGFIDM Atoms - label
    SgfidmChipComponent,
    // SGFIDM Atoms - numeric indicator
    SgfidmBadgeComponent,
    // SGFIDM Atoms - visual identity
    SgfidmAvatarComponent,
    // SGFIDM Atoms - visual separator
    SgfidmDividerComponent,
    // SGFIDM Atoms - tab navigation
    SgfidmTabsComponent,
    // SGFIDM Atoms - contextual info
    SgfidmTooltipComponent,
    // SGFIDM Atoms - loading state
    SgfidmProgressComponent,
    // SGFIDM Atoms - PIN entry
    SgfidmPinInputComponent,
    // SGFIDM Molecules
    SgfidmFormFieldComponent,
    SgfidmPasswordFieldComponent,
    SgfidmPinFieldComponent,
    SgfidmAuthCardComponent,
    SgfidmEmptyStateComponent,
    SgfidmIndicatorCardComponent,
    SgfidmPanelCardComponent,
    SgfidmSegmentedButtonComponent,
    SgfidmSelectComponent,
    SgfidmSidebarItemComponent,
    SgfidmDropdownItemComponent,
    SgfidmSearchBarComponent,
    SgfidmPaginationComponent,
    SgfidmTableComponent,
    SgfidmWidgetComponent,
    SgfidmTicketComponent,
    SgfidmDialogComponent,
    SgfidmNotificationComponent,
    SgfidmTopBarComponent,
  ],
})
export class SharedModule { }

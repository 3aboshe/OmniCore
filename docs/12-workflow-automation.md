# OmniCore MENA - Workflow & Automation Engine Implementation

## Executive Summary

OmniCore's workflow engine implements a flexible state machine system that enables businesses to model and execute custom workflows with approval chains, automation triggers, and conditional logic. The engine supports all business types in Iraq with configurable workflows for invoices, purchase orders, and other business processes.

---

## Architecture Overview

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                      WORKFLOW ENGINE ARCHITECTURE                           │
│                                                                             │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐   │
│  │   Client     │  │   Workflow   │  │   State      │  │  Automation  │   │
│  │  (Flutter)   │◄─┤   Controller │◄─┤   Machine    │◄─┤   Engine     │   │
│  │              │  │              │  │              │  │              │   │
│  └──────────────┘  └──────────────┘  └──────────────┘  └──────────────┘   │
│                                │              │              │             │
│                                ▼              ▼              ▼             │
│                        ┌──────────────┐  ┌──────────────┐  ┌────────────┐ │
│                        │   Workflow   │  │   Workflow   │  │   Action   │ │
│                        │   Definition │  │   Instance   │  │   Executor │ │
│                        │     Store    │  │     Store    │  │            │ │
│                        └──────────────┘  └──────────────┘  └────────────┘ │
│                                                                             │
│  Workflow Flow:                                                              │
│  1. Define workflow (states, transitions, conditions)                       │
│  2. Create workflow instance for entity                                     │
│  3. User triggers transition                                                │
│  4. State machine validates transition                                      │
│  5. Check conditions & permissions                                          │
│  6. Execute pre-transition actions                                          │
│  7. Update state                                                            │
│  8. Execute post-transition actions                                         │
│  9. Trigger automations                                                     │
│ 10. Update workflow instance                                                │
│ 11. Notify stakeholders                                                     │
│                                                                             │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## 1. State Machine Implementation

### Core State Machine

```typescript
// workflows/state-machine.service.ts
@Injectable()
export class StateMachineService {
  async executeTransition(
    workflowId: string,
    entityId: string,
    transitionName: string,
    userId: string,
    context?: any,
  ): Promise<WorkflowExecutionResult> {
    // 1. Load workflow definition
    const workflow = await this.getWorkflow(workflowId);
    if (!workflow) {
      throw new NotFoundException('Workflow not found');
    }

    // 2. Load workflow instance
    const instance = await this.getWorkflowInstance(entityId);
    if (!instance) {
      throw new NotFoundException('Workflow instance not found');
    }

    // 3. Get current state
    const currentState = instance.currentState;

    // 4. Find transition
    const transition = this.findTransition(
      workflow.definition,
      currentState,
      transitionName,
    );

    if (!transition) {
      throw new BadRequestException('Invalid transition');
    }

    // 5. Validate transition conditions
    const conditionsMet = await this.validateConditions(
      transition.conditions,
      instance,
      context,
    );

    if (!conditionsMet) {
      throw new BadRequestException('Transition conditions not met');
    }

    // 6. Check permissions
    const hasPermission = await this.checkTransitionPermission(
      userId,
      transition,
      instance,
    );

    if (!hasPermission) {
      throw new ForbiddenException('Insufficient permissions for transition');
    }

    // 7. Execute pre-transition actions
    await this.executePreTransitionActions(transition, instance, context);

    // 8. Update state
    const previousState = instance.currentState;
    const newState = transition.to;

    const updatedInstance = await this.updateWorkflowState(
      entityId,
      newState,
      transitionName,
      userId,
    );

    // 9. Execute post-transition actions
    await this.executePostTransitionActions(
      transition,
      updatedInstance,
      previousState,
      newState,
      context,
    );

    // 10. Trigger automations
    await this.triggerAutomations(
      transition,
      updatedInstance,
      previousState,
      newState,
    );

    // 11. Send notifications
    await this.sendNotifications(
      workflow,
      transition,
      updatedInstance,
      userId,
    );

    return {
      success: true,
      instance: updatedInstance,
      from: previousState,
      to: newState,
      transition: transitionName,
    };
  }

  private findTransition(
    definition: WorkflowDefinition,
    fromState: string,
    transitionName: string,
  ): WorkflowTransition | null {
    return definition.transitions.find(
      (t) => t.from === fromState && t.name === transitionName,
    );
  }

  private async validateConditions(
    conditions: TransitionCondition[],
    instance: WorkflowInstance,
    context?: any,
  ): Promise<boolean> {
    if (!conditions || conditions.length === 0) {
      return true;
    }

    for (const condition of conditions) {
      const met = await this.evaluateCondition(condition, instance, context);
      if (!met) {
        return false;
      }
    }

    return true;
  }

  private async evaluateCondition(
    condition: TransitionCondition,
    instance: WorkflowInstance,
    context?: any,
  ): Promise<boolean> {
    let value: any;

    switch (condition.type) {
      case 'field':
        // Get field value from entity
        value = await this.getEntityFieldValue(instance.entityId, condition.field);
        break;

      case 'state':
        value = instance.currentState;
        break;

      case 'amount':
        const amount = await this.getEntityFieldValue(instance.entityId, 'totalAmount');
        value = Number(amount);
        break;

      case 'date':
        const dateValue = await this.getEntityFieldValue(instance.entityId, condition.field);
        value = new Date(dateValue);
        break;

      case 'custom':
        // Execute custom validation function
        value = await this.executeCustomValidation(condition, instance, context);
        break;

      default:
        return false;
    }

    return this.compare(value, condition.operator, condition.value);
  }

  private compare(actual: any, operator: string, expected: any): boolean {
    switch (operator) {
      case 'equals':
        return actual === expected;
      case 'not_equals':
        return actual !== expected;
      case 'greater_than':
        return Number(actual) > Number(expected);
      case 'less_than':
        return Number(actual) < Number(expected);
      case 'greater_than_or_equal':
        return Number(actual) >= Number(expected);
      case 'less_than_or_equal':
        return Number(actual) <= Number(expected);
      case 'in':
        return Array.isArray(expected) && expected.includes(actual);
      case 'not_in':
        return Array.isArray(expected) && !expected.includes(actual);
      case 'is_null':
        return actual === null || actual === undefined;
      case 'is_not_null':
        return actual !== null && actual !== undefined;
      case 'contains':
        return String(actual).includes(String(expected));
      default:
        return false;
    }
  }

  private async checkTransitionPermission(
    userId: string,
    transition: WorkflowTransition,
    instance: WorkflowInstance,
  ): Promise<boolean> {
    if (!transition.permissions || transition.permissions.length === 0) {
      return true; // No permission restrictions
    }

    const user = await this.getUser(userId);

    return transition.permissions.some((permission) => {
      if (permission.type === 'role') {
        return user.role === permission.value;
      }
      if (permission.type === 'user') {
        return userId === permission.value;
      }
      if (permission.type === 'department') {
        return user.department === permission.value;
      }
      return false;
    });
  }
}
```

### Workflow Definition Structure

```typescript
// workflows/workflow.types.ts
interface WorkflowDefinition {
  states: WorkflowState[];
  transitions: WorkflowTransition[];
  variables?: WorkflowVariable[];
}

interface WorkflowState {
  id: string;
  name: string;
  label: Translation;
  color?: string;
  isInitial: boolean;
  isFinal: boolean;
  isBlocked?: boolean; // Cannot transition out
  onEnter?: WorkflowAction[];
  onExit?: WorkflowAction[];
  permissions?: StatePermission[];
}

interface WorkflowTransition {
  id: string;
  name: string;
  label: Translation;
  from: string; // from state ID
  to: string; // to state ID
  conditions?: TransitionCondition[];
  permissions?: TransitionPermission[];
  actions?: WorkflowAction[];
  automation?: AutomationRule;
}

interface TransitionCondition {
  type: 'field' | 'state' | 'amount' | 'date' | 'custom';
  field?: string;
  operator: string;
  value: any;
  customFunction?: string;
}

interface WorkflowAction {
  type: 'email' | 'webhook' | 'field_update' | 'notification' | 'script';
  config: any;
  conditions?: TransitionCondition[];
}

interface AutomationRule {
  trigger: 'on_enter' | 'on_exit' | 'on_transition' | 'scheduled';
  conditions?: TransitionCondition[];
  actions: WorkflowAction[];
  schedule?: CronExpression;
}

interface Translation {
  ar: string;
  en: string;
}
```

---

## 2. Business Process Modeling

### Invoice Approval Workflow

```typescript
// workflows/invoice-workflow.ts
export const INVOICE_APPROVAL_WORKFLOW: WorkflowDefinition = {
  states: [
    {
      id: 'draft',
      name: 'draft',
      label: { ar: 'مسودة', en: 'Draft' },
      color: '#gray',
      isInitial: true,
      onEnter: [
        {
          type: 'notification',
          config: {
            template: 'invoice_draft_created',
            recipients: ['creator'],
          },
        },
      ],
    },
    {
      id: 'pending_approval',
      name: 'pending_approval',
      label: { ar: 'في انتظار الموافقة', en: 'Pending Approval' },
      color: '#orange',
      onEnter: [
        {
          type: 'email',
          config: {
            template: 'invoice_pending_approval',
            recipients: ['manager'],
          },
        },
      ],
    },
    {
      id: 'approved',
      name: 'approved',
      label: { ar: 'موافق عليه', en: 'Approved' },
      color: '#green',
      isFinal: false,
      onEnter: [
        {
          type: 'notification',
          config: {
            template: 'invoice_approved',
            recipients: ['creator', 'customer'],
          },
        },
        {
          type: 'field_update',
          config: {
            field: 'approvedAt',
            value: 'now',
          },
        },
      ],
    },
    {
      id: 'paid',
      name: 'paid',
      label: { ar: 'مدفوع', en: 'Paid' },
      color: '#blue',
      isFinal: true,
      onEnter: [
        {
          type: 'notification',
          config: {
            template: 'invoice_paid',
            recipients: ['creator', 'customer'],
          },
        },
      ],
    },
    {
      id: 'cancelled',
      name: 'cancelled',
      label: { ar: 'ملغي', en: 'Cancelled' },
      color: '#red',
      isFinal: true,
      onEnter: [
        {
          type: 'notification',
          config: {
            template: 'invoice_cancelled',
            recipients: ['creator'],
          },
        },
      ],
    },
  ],
  transitions: [
    {
      id: 'submit_for_approval',
      name: 'submit_for_approval',
      label: { ar: 'إرسال للموافقة', en: 'Submit for Approval' },
      from: 'draft',
      to: 'pending_approval',
      permissions: [
        { type: 'role', value: 'salesperson' },
        { type: 'role', value: 'manager' },
      ],
      conditions: [
        {
          type: 'field',
          field: 'totalAmount',
          operator: 'greater_than',
          value: 0,
        },
      ],
      actions: [
        {
          type: 'field_update',
          config: {
            field: 'submittedAt',
            value: 'now',
          },
        },
      ],
    },
    {
      id: 'approve',
      name: 'approve',
      label: { ar: 'موافقة', en: 'Approve' },
      from: 'pending_approval',
      to: 'approved',
      permissions: [
        { type: 'role', value: 'manager' },
        { type: 'role', value: 'owner' },
      ],
      conditions: [
        {
          type: 'amount',
          operator: 'less_than_or_equal',
          value: 1000000, // 1 million IQD
        },
      ],
      actions: [
        {
          type: 'field_update',
          config: {
            field: 'approvedAt',
            value: 'now',
          },
        },
        {
          type: 'field_update',
          config: {
            field: 'approvedBy',
            value: 'current_user',
          },
        },
      ],
    },
    {
      id: 'reject',
      name: 'reject',
      label: { ar: 'رفض', en: 'Reject' },
      from: 'pending_approval',
      to: 'draft',
      permissions: [
        { type: 'role', value: 'manager' },
        { type: 'role', value: 'owner' },
      ],
      actions: [
        {
          type: 'email',
          config: {
            template: 'invoice_rejected',
            recipients: ['creator'],
          },
        },
      ],
    },
    {
      id: 'mark_paid',
      name: 'mark_paid',
      label: { ar: 'تحديد كمدفوع', en: 'Mark as Paid' },
      from: 'approved',
      to: 'paid',
      permissions: [
        { type: 'role', value: 'cashier' },
        { type: 'role', value: 'accountant' },
      ],
      automation: {
        trigger: 'on_transition',
        actions: [
          {
            type: 'field_update',
            config: {
              field: 'paidAt',
              value: 'now',
            },
          },
          {
            type: 'webhook',
            config: {
              url: 'https://api.accounting-system.com/webhook',
              event: 'invoice_paid',
            },
          },
        ],
      },
    },
    {
      id: 'cancel',
      name: 'cancel',
      label: { ar: 'إلغاء', en: 'Cancel' },
      from: 'draft',
      to: 'cancelled',
      permissions: [
        { type: 'role', value: 'manager' },
        { type: 'role', value: 'owner' },
      ],
    },
  ],
};
```

### Purchase Order Workflow

```typescript
// workflows/purchase-order-workflow.ts
export const PURCHASE_ORDER_WORKFLOW: WorkflowDefinition = {
  states: [
    {
      id: 'draft',
      name: 'draft',
      label: { ar: 'مسودة', en: 'Draft' },
      isInitial: true,
    },
    {
      id: 'sent',
      name: 'sent',
      label: { ar: 'تم الإرسال', en: 'Sent' },
      onEnter: [
        {
          type: 'email',
          config: {
            template: 'purchase_order_sent',
            recipients: ['supplier'],
          },
        },
      ],
    },
    {
      id: 'confirmed',
      name: 'confirmed',
      label: { ar: 'مؤكد', en: 'Confirmed' },
      onEnter: [
        {
          type: 'notification',
          config: {
            template: 'purchase_order_confirmed',
            recipients: ['purchasing_team'],
          },
        },
      ],
    },
    {
      id: 'partially_received',
      name: 'partially_received',
      label: { ar: 'مستلم جزئياً', en: 'Partially Received' },
    },
    {
      id: 'received',
      name: 'received',
      label: { ar: 'مستلم', en: 'Received' },
      isFinal: true,
      onEnter: [
        {
          type: 'notification',
          config: {
            template: 'purchase_order_completed',
            recipients: ['purchasing_team', 'supplier'],
          },
        },
      ],
    },
    {
      id: 'cancelled',
      name: 'cancelled',
      label: { ar: 'ملغي', en: 'Cancelled' },
      isFinal: true,
    },
  ],
  transitions: [
    {
      id: 'send_to_supplier',
      name: 'send_to_supplier',
      from: 'draft',
      to: 'sent',
      permissions: [{ type: 'role', value: 'purchasing_manager' }],
    },
    {
      id: 'confirm',
      name: 'confirm',
      from: 'sent',
      to: 'confirmed',
      permissions: [{ type: 'role', value: 'supplier' }],
    },
    {
      id: 'mark_received',
      name: 'mark_received',
      from: 'confirmed',
      to: 'received',
      permissions: [
        { type: 'role', value: 'warehouse_manager' },
        { type: 'role', value: 'warehouse_staff' },
      ],
      automation: {
        trigger: 'on_transition',
        actions: [
          {
            type: 'script',
            config: {
              script: 'update_inventory_from_po',
            },
          },
        ],
      },
    },
    {
      id: 'cancel',
      name: 'cancel',
      from: 'draft',
      to: 'cancelled',
      permissions: [
        { type: 'role', value: 'purchasing_manager' },
        { type: 'role', value: 'owner' },
      ],
    },
  ],
};
```

### Restaurant Order Workflow

```typescript
// workflows/restaurant-order-workflow.ts
export const RESTAURANT_ORDER_WORKFLOW: WorkflowDefinition = {
  states: [
    {
      id: 'placed',
      name: 'placed',
      label: { ar: 'تم الطلب', en: 'Placed' },
      isInitial: true,
      onEnter: [
        {
          type: 'notification',
          config: {
            template: 'new_order',
            recipients: ['kitchen'],
          },
        },
      ],
    },
    {
      id: 'preparing',
      name: 'preparing',
      label: { ar: 'جاري التحضير', en: 'Preparing' },
      onEnter: [
        {
          type: 'notification',
          config: {
            template: 'order_to_kitchen',
            recipients: ['kitchen_display'],
          },
        },
      ],
    },
    {
      id: 'ready',
      name: 'ready',
      label: { ar: 'جاهز', en: 'Ready' },
      onEnter: [
        {
          type: 'notification',
          config: {
            template: 'order_ready',
            recipients: ['waiter', 'customer'],
          },
        },
      ],
    },
    {
      id: 'served',
      name: 'served',
      label: { ar: 'تم التقديم', en: 'Served' },
      isFinal: true,
    },
    {
      id: 'cancelled',
      name: 'cancelled',
      label: { ar: 'ملغي', en: 'Cancelled' },
      isFinal: true,
    },
  ],
  transitions: [
    {
      id: 'start_preparing',
      name: 'start_preparing',
      from: 'placed',
      to: 'preparing',
      permissions: [{ type: 'role', value: 'chef' }],
    },
    {
      id: 'mark_ready',
      name: 'mark_ready',
      from: 'preparing',
      to: 'ready',
      permissions: [{ type: 'role', value: 'chef' }],
    },
    {
      id: 'serve',
      name: 'serve',
      from: 'ready',
      to: 'served',
      permissions: [{ type: 'role', value: 'waiter' }],
    },
  ],
};
```

---

## 3. Automation Engine

### Automation Actions

```typescript
// automation/action-executor.service.ts
@Injectable()
export class ActionExecutorService {
  async execute(action: WorkflowAction, context: AutomationContext): Promise<any> {
    switch (action.type) {
      case 'email':
        return this.sendEmail(action.config, context);

      case 'sms':
        return this.sendSMS(action.config, context);

      case 'notification':
        return this.sendNotification(action.config, context);

      case 'webhook':
        return this.callWebhook(action.config, context);

      case 'field_update':
        return this.updateField(action.config, context);

      case 'script':
        return this.executeScript(action.config, context);

      case 'approval_request':
        return this.createApprovalRequest(action.config, context);

      default:
        throw new Error(`Unknown action type: ${action.type}`);
    }
  }

  private async sendEmail(
    config: EmailActionConfig,
    context: AutomationContext,
  ): Promise<void> {
    const template = await this.getTemplate(config.template);
    const rendered = this.renderTemplate(template, context);

    await this.emailService.send({
      to: this.resolveRecipients(config.recipients, context),
      subject: rendered.subject,
      html: rendered.html,
      text: rendered.text,
    });
  }

  private async sendSMS(
    config: SmsActionConfig,
    context: AutomationContext,
  ): Promise<void> {
    const template = await this.getTemplate(config.template);
    const rendered = this.renderTemplate(template, context);

    await this.smsService.send({
      to: this.resolveRecipients(config.recipients, context),
      message: rendered.text,
    });
  }

  private async callWebhook(
    config: WebhookActionConfig,
    context: AutomationContext,
  ): Promise<void> {
    const payload = {
      event: config.event,
      workflow: context.workflowName,
      entity: context.entityType,
      entityId: context.entityId,
      state: context.currentState,
      data: context.entityData,
      timestamp: new Date().toISOString(),
    };

    await this.httpService.post(config.url, payload, {
      headers: {
        'X-Webhook-Signature': this.signPayload(payload, config.secret),
      },
      timeout: 5000,
    }).toPromise();
  }

  private async updateField(
    config: FieldUpdateConfig,
    context: AutomationContext,
  ): Promise<void> {
    const value = config.value === 'now'
      ? new Date()
      : config.value;

    await this.entityService.updateField(
      context.entityType,
      context.entityId,
      config.field,
      value,
    );
  }

  private async executeScript(
    config: ScriptActionConfig,
    context: AutomationContext,
  ): Promise<any> {
    const script = await this.getScript(config.scriptName);

    // Execute script in sandbox
    const vm = new VM({
      timeout: 5000,
      sandbox: {
        entity: context.entityData,
        workflow: context.workflowData,
        services: this.getScriptServices(),
      },
    });

    return vm.run(script);
  }

  private async createApprovalRequest(
    config: ApprovalRequestConfig,
    context: AutomationContext,
  ): Promise<void> {
    const approvers = await this.getApprovers(config.approvers, context);

    for (const approverId of approvers) {
      await this.approvalService.create({
        entityType: context.entityType,
        entityId: context.entityId,
        workflowId: context.workflowId,
        approverId,
        requestedBy: context.userId,
        dueDate: config.dueDate,
        priority: config.priority || 'normal',
        comments: config.comments,
      });
    }
  }
}
```

### Scheduled Automations

```typescript
// automation/scheduled-automation.service.ts
@Injectable()
export class ScheduledAutomationService {
  async processScheduledAutomations(): Promise<void> {
    // Get all scheduled automations
    const automations = await this.prisma.automation.findMany({
      where: {
        trigger: 'scheduled',
        isActive: true,
      },
    });

    for (const automation of automations) {
      try {
        // Check if automation should run
        const shouldRun = await this.shouldRunAutomation(automation);

        if (shouldRun) {
          await this.executeAutomation(automation);

          // Update last run timestamp
          await this.prisma.automation.update({
            where: { id: automation.id },
            data: { lastRunAt: new Date() },
          });
        }
      } catch (error) {
        console.error(`Failed to execute automation ${automation.id}:`, error);

        // Log error
        await this.auditService.log({
          action: 'automation_error',
          entity: 'automation',
          entityId: automation.id,
          changes: {
            error: error.message,
            automation: automation.name,
          },
        });
      }
    }
  }

  private async shouldRunAutomation(automation: Automation): Promise<boolean> {
    const schedule = automation.schedule; // Cron expression
    const lastRun = automation.lastRunAt;

    // Check if enough time has passed based on cron
    const cron = new Cron(schedule);
    const nextRun = cron.nextRun(lastRun);

    return nextRun <= new Date();
  }
}
```

---

## 4. Approval Chains

### Approval Service

```typescript
// workflows/approval.service.ts
@Injectable()
export class ApprovalService {
  async create(request: CreateApprovalRequest): Promise<Approval> {
    // Create approval record
    const approval = await this.prisma.approval.create({
      data: {
        entityType: request.entityType,
        entityId: request.entityId,
        workflowId: request.workflowId,
        approverId: request.approverId,
        requestedBy: request.requestedBy,
        status: 'pending',
        dueDate: request.dueDate,
        priority: request.priority,
        comments: request.comments,
      },
      include: {
        approver: true,
        requestedByUser: true,
      },
    });

    // Send notification to approver
    await this.notificationService.send({
      userId: request.approverId,
      type: 'approval_request',
      title: 'Approval Required',
      message: `Approval required for ${request.entityType}`,
      data: {
        approvalId: approval.id,
        entityType: request.entityType,
        entityId: request.entityId,
      },
    });

    return approval;
  }

  async approve(
    approvalId: string,
    userId: string,
    comments?: string,
  ): Promise<Approval> {
    const approval = await this.prisma.approval.findUnique({
      where: { id: approvalId },
    });

    if (!approval) {
      throw new NotFoundException('Approval not found');
    }

    if (approval.approverId !== userId) {
      throw new ForbiddenException('Not authorized to approve this request');
    }

    if (approval.status !== 'pending') {
      throw new BadRequestException('Approval already processed');
    }

    // Update approval
    const updated = await this.prisma.approval.update({
      where: { id: approvalId },
      data: {
        status: 'approved',
        approvedAt: new Date(),
        approvedBy: userId,
        comments,
      },
    });

    // Execute approval workflow transition
    await this.workflowService.executeTransition(
      approval.workflowId,
      approval.entityId,
      'approve',
      userId,
      { approvalId, comments },
    );

    // Notify requester
    await this.notificationService.send({
      userId: approval.requestedBy,
      type: 'approval_approved',
      title: 'Request Approved',
      message: 'Your request has been approved',
      data: { approvalId },
    });

    return updated;
  }

  async reject(
    approvalId: string,
    userId: string,
    comments: string,
  ): Promise<Approval> {
    const approval = await this.prisma.approval.findUnique({
      where: { id: approvalId },
    });

    if (!approval) {
      throw new NotFoundException('Approval not found');
    }

    if (approval.approverId !== userId) {
      throw new ForbiddenException('Not authorized to reject this request');
    }

    // Update approval
    const updated = await this.prisma.approval.update({
      where: { id: approvalId },
      data: {
        status: 'rejected',
        rejectedAt: new Date(),
        rejectedBy: userId,
        comments,
      },
    });

    // Execute rejection workflow transition
    await this.workflowService.executeTransition(
      approval.workflowId,
      approval.entityId,
      'reject',
      userId,
      { approvalId, comments },
    );

    // Notify requester
    await this.notificationService.send({
      userId: approval.requestedBy,
      type: 'approval_rejected',
      title: 'Request Rejected',
      message: 'Your request has been rejected',
      data: { approvalId, comments },
    });

    return updated;
  }

  async getPendingApprovals(approverId: string): Promise<Approval[]> {
    return this.prisma.approval.findMany({
      where: {
        approverId,
        status: 'pending',
        OR: [
          { dueDate: null },
          { dueDate: { gte: new Date() } },
        ],
      },
      include: {
        requestedByUser: true,
      },
      orderBy: [
        { priority: 'desc' },
        { createdAt: 'asc' },
      ],
    });
  }
}
```

### Multi-Level Approval Example

```typescript
// workflows/multi-level-approval.ts
export const HIGH_VALUE_INVOICE_APPROVAL: WorkflowDefinition = {
  states: [
    {
      id: 'draft',
      name: 'draft',
      label: { ar: 'مسودة', en: 'Draft' },
      isInitial: true,
    },
    {
      id: 'pending_manager',
      name: 'pending_manager',
      label: { ar: 'في انتظار مدير الفرع', en: 'Pending Branch Manager' },
      onEnter: [
        {
          type: 'approval_request',
          config: {
            approvers: ['branch_manager'],
            dueDate: '+2 days',
            priority: 'high',
          },
        },
      ],
    },
    {
      id: 'pending_owner',
      name: 'pending_owner',
      label: { ar: 'في انتظار المالك', en: 'Pending Owner' },
      onEnter: [
        {
          type: 'approval_request',
          config: {
            approvers: ['owner'],
            dueDate: '+1 day',
            priority: 'urgent',
          },
        },
      ],
    },
    {
      id: 'approved',
      name: 'approved',
      label: { ar: 'موافق عليه', en: 'Approved' },
      isFinal: true,
    },
    {
      id: 'rejected',
      name: 'rejected',
      label: { ar: 'مرفوض', en: 'Rejected' },
      isFinal: true,
    },
  ],
  transitions: [
    {
      id: 'submit',
      from: 'draft',
      to: 'pending_manager',
      conditions: [
        {
          type: 'amount',
          operator: 'greater_than',
          value: 1000000,
        },
      ],
    },
    {
      id: 'approve_manager',
      from: 'pending_manager',
      to: 'pending_owner',
      conditions: [
        {
          type: 'amount',
          operator: 'greater_than',
          value: 5000000,
        },
      ],
    },
    {
      id: 'approve_and_forward',
      from: 'pending_manager',
      to: 'approved',
      conditions: [
        {
          type: 'amount',
          operator: 'less_than_or_equal',
          value: 5000000,
        },
      ],
    },
    {
      id: 'approve_owner',
      from: 'pending_owner',
      to: 'approved',
    },
    {
      id: 'reject_any',
      from: 'pending_manager',
      to: 'rejected',
    },
    {
      id: 'reject_any',
      from: 'pending_owner',
      to: 'rejected',
    },
  ],
};
```

---

## 5. Workflow Monitoring & Analytics

### Workflow Analytics

```typescript
// workflows/workflow-analytics.service.ts
@Injectable()
export class WorkflowAnalyticsService {
  async getWorkflowMetrics(
    workflowId: string,
    startDate: Date,
    endDate: Date,
  ): Promise<WorkflowMetrics> {
    const instances = await this.prisma.workflowInstance.findMany({
      where: {
        workflowId,
        createdAt: {
          gte: startDate,
          lte: endDate,
        },
      },
      include: {
        workflow: true,
      },
    });

    // Calculate metrics
    const totalInstances = instances.length;
    const completedInstances = instances.filter(
      (i) => i.workflow.definition.states.find((s) => s.id === i.currentState)?.isFinal,
    ).length;

    const averageCompletionTime = this.calculateAverageCompletionTime(instances);
    const bottlenecks = this.identifyBottlenecks(instances);
    const transitionFrequency = this.getTransitionFrequency(instances);

    return {
      totalInstances,
      completedInstances,
      completionRate: totalInstances > 0 ? completedInstances / totalInstances : 0,
      averageCompletionTime,
      bottlenecks,
      transitionFrequency,
    };
  }

  private calculateAverageCompletionTime(
    instances: WorkflowInstance[],
  ): number {
    const completed = instances.filter((i) => {
      const currentState = i.workflow.definition.states.find(
        (s) => s.id === i.currentState,
      );
      return currentState?.isFinal;
    });

    if (completed.length === 0) {
      return 0;
    }

    const totalTime = completed.reduce((sum, instance) => {
      const timeInMs = instance.updatedAt.getTime() - instance.createdAt.getTime();
      return sum + timeInMs;
    }, 0);

    return totalTime / completed.length; // Average in milliseconds
  }

  private identifyBottlenecks(
    instances: WorkflowInstance[],
  ): BottleneckInfo[] {
    const stateDurations: Map<string, number[]> = new Map();

    // Calculate time spent in each state
    instances.forEach((instance) => {
      const history = instance.history as StateHistoryEntry[];

      for (let i = 0; i < history.length - 1; i++) {
        const state = history[i].to;
        const duration = new Date(history[i + 1].timestamp).getTime() -
          new Date(history[i].timestamp).getTime();

        if (!stateDurations.has(state)) {
          stateDurations.set(state, []);
        }
        stateDurations.get(state).push(duration);
      }
    });

    // Find states with longest average duration
    const bottlenecks = Array.from(stateDurations.entries())
      .map(([state, durations]) => ({
        state,
        averageDuration: durations.reduce((a, b) => a + b, 0) / durations.length,
        instanceCount: durations.length,
      }))
      .sort((a, b) => b.averageDuration - a.averageDuration)
      .slice(0, 5);

    return bottlenecks;
  }

  async generateWorkflowReport(
    workflowId: string,
    format: 'pdf' | 'xlsx' | 'csv',
  ): Promise<string> {
    const metrics = await this.getWorkflowMetrics(
      workflowId,
      new Date(Date.now() - 30 * 24 * 60 * 60 * 1000), // Last 30 days
      new Date(),
    );

    switch (format) {
      case 'pdf':
        return this.generatePdfReport(metrics);
      case 'xlsx':
        return this.generateExcelReport(metrics);
      case 'csv':
        return this.generateCsvReport(metrics);
      default:
        throw new Error('Unsupported format');
    }
  }
}
```

---

## 6. Workflow API Endpoints

### Workflow Controller

```typescript
// workflows/workflows.controller.ts
@Controller('workflows')
export class WorkflowsController {
  constructor(private workflowsService: WorkflowService) {}

  @Post()
  @UseGuards(JwtAuthGuard, PoliciesGuard)
  @Policy('workflow', 'create')
  async create(@Body() dto: CreateWorkflowDto): Promise<Workflow> {
    return this.workflowsService.create(dto);
  }

  @Get()
  @UseGuards(JwtAuthGuard)
  async findAll(@Query() query: WorkflowQueryDto): Promise<Workflow[]> {
    return this.workflowsService.findAll(query);
  }

  @Get(':id')
  @UseGuards(JwtAuthGuard)
  async findOne(@Param('id') id: string): Promise<Workflow> {
    return this.workflowsService.findOne(id);
  }

  @Put(':id')
  @UseGuards(JwtAuthGuard, PoliciesGuard)
  @Policy('workflow', 'update')
  async update(
    @Param('id') id: string,
    @Body() dto: UpdateWorkflowDto,
  ): Promise<Workflow> {
    return this.workflowsService.update(id, dto);
  }

  @Post(':id/activate')
  @UseGuards(JwtAuthGuard, PoliciesGuard)
  @Policy('workflow', 'update')
  async activate(@Param('id') id: string): Promise<void> {
    await this.workflowsService.activate(id);
  }

  @Post(':id/deactivate')
  @UseGuards(JwtAuthGuard, PoliciesGuard)
  @Policy('workflow', 'update')
  async deactivate(@Param('id') id: string): Promise<void> {
    await this.workflowsService.deactivate(id);
  }

  @Post(':id/transition')
  @UseGuards(JwtAuthGuard)
  async executeTransition(
    @Param('id') id: string,
    @Body() dto: ExecuteTransitionDto,
    @Req() request: Request,
  ): Promise<WorkflowExecutionResult> {
    const user = (request as any).user;

    return this.workflowsService.executeTransition(
      id,
      dto.entityId,
      dto.transitionName,
      user.sub,
      dto.context,
    );
  }

  @Get('instances/:entityId')
  @UseGuards(JwtAuthGuard)
  async getInstance(@Param('entityId') entityId: string): Promise<WorkflowInstance> {
    return this.workflowsService.getInstance(entityId);
  }

  @Get('instances/:entityId/history')
  @UseGuards(JwtAuthGuard)
  async getHistory(
    @Param('entityId') entityId: string,
  ): Promise<StateHistoryEntry[]> {
    return this.workflowsService.getHistory(entityId);
  }

  @Get(':id/metrics')
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles('administrator', 'owner')
  async getMetrics(
    @Param('id') id: string,
    @Query() query: MetricsQueryDto,
  ): Promise<WorkflowMetrics> {
    return this.workflowsService.getMetrics(id, query.startDate, query.endDate);
  }
}
```

---

## Conclusion

OmniCore's workflow engine provides:

1. **Flexible State Machine**: Configurable states and transitions
2. **Business Process Modeling**: Visual workflow definitions
3. **Conditional Logic**: Field-based, amount-based, and custom conditions
4. **Approval Chains**: Multi-level approval workflows
5. **Automation Actions**: Email, SMS, webhook, field updates, scripts
6. **Scheduled Automations**: Time-based triggers
7. **Permission Control**: Role and user-based transition permissions
8. **Monitoring & Analytics**: Workflow performance metrics
9. **State History**: Complete audit trail of state changes
10. **REST API**: Full CRUD operations and workflow execution

The engine supports all Iraqi business types with customizable workflows for invoices, purchase orders, and any other business process.

**Next Steps**: Proceed to Deliverable #13 - Offline Sync Strategy

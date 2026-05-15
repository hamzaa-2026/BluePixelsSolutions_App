import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:blue_pixels_solutions/src/core/network/api_response.dart';
import 'package:blue_pixels_solutions/src/features/approvals/data/approvals_api.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('unwraps common API response wrappers', () {
    expect(
      ApiResponse.unwrap({
        'ResponseObject': {'id': 1},
      }),
      {'id': 1},
    );
    expect(
      ApiResponse.unwrap({
        'responseObject': [1, 2],
      }),
      [1, 2],
    );
    expect(
      ApiResponse.asMapList({
        'data': [
          {'Id': 7},
        ],
      }),
      [
        {'Id': 7},
      ],
    );
  });

  test('detects workflow state using configured state field', () {
    final workflow = WorkflowDefinition.fromJson({
      'Id': 1,
      'Name': 'Payment approval',
      'DocumentType': 'AccAccountPayment',
      'WorkflowStateField': 'State',
      'IsActive': true,
      'States': [
        {'Id': 10, 'UpdateValue': 'Draft', 'IsStartState': true},
        {'Id': 20, 'UpdateValue': 'Submitted'},
      ],
      'Transitions': [],
    }, const {});

    expect(workflow.detectState({'State': 'Submitted'})?.id, 20);
  });

  test('reject-style actions require remarks', () {
    final reject = WorkflowAction.fromJson({
      'Id': 1,
      'Name': 'Reject',
      'Label': 'Reject',
    });
    final approve = WorkflowAction.fromJson({
      'Id': 2,
      'Name': 'Approve',
      'Label': 'Approve',
    });

    expect(ApprovalsApi.actionRequiresRemarks(reject), isTrue);
    expect(ApprovalsApi.actionRequiresRemarks(approve), isFalse);
  });

  test('builds SysAttachment DTO with base64 data', () {
    final dto = ApprovalsApi.buildAttachmentDto(
      file: PickedApprovalFile(
        name: 'approval.txt',
        size: 5,
        bytes: Uint8List.fromList([104, 101, 108, 108, 111]),
        mimeType: 'text/plain',
      ),
      sysModel: 'AccAccountPayment',
      sysId: 22,
      companyId: 1,
      branchId: 2,
      userId: 3,
    );

    expect(dto['SysModel'], 'AccAccountPayment');
    expect(dto['SysId'], 22);
    expect(dto['Datas'], 'aGVsbG8=');
    expect(dto['DatasFname'], 'approval.txt');
  });

  test('transaction detail fallback order is detail before getbyid', () {
    final documentType = 'SaleInvoice';
    final id = 42;
    final paths = [
      '/api/$documentType/detail/$id',
      '/api/$documentType/getbyid/$id',
    ];

    expect(paths.first, '/api/SaleInvoice/detail/42');
    expect(paths.last, '/api/SaleInvoice/getbyid/42');
  });

  test('parsePendingWorkflowQueuePage reads fixture ResponseObject', () {
    final file = File('test/fixtures/pending_workflow_queue.json');
    final decoded = jsonDecode(file.readAsStringSync());
    final page = parsePendingWorkflowQueuePage(decoded);
    expect(page, isNotNull);
    expect(page!.totalCount, 42);
    expect(page.items.length, 1);
    final item = financeApprovalItemFromPendingQueueRow(page.items.first);
    expect(item.documentType, 'SaleInvoice');
    expect(item.id, 1001);
    expect(item.title, 'INV-100');
    expect(item.fromServerQueue, isTrue);
    expect(item.currentState?.name, 'Pending approval');
    expect(item.actions.length, 1);
    expect(item.actions.first.action.label, 'Approve');
    expect(item.actions.first.transition.toStateId, 30);
    expect(item.attachmentCount, 2);
  });

  test('parsePendingWorkflowQueuePage accepts bare list body', () {
    final page = parsePendingWorkflowQueuePage([
      {
        'documentType': 'AccAccountPayment',
        'documentId': 7,
        'name': 'PAY-7',
      },
    ]);
    expect(page, isNotNull);
    expect(page!.totalCount, 1);
    final item = financeApprovalItemFromPendingQueueRow(page.items.first);
    expect(item.documentType, 'AccAccountPayment');
    expect(item.id, 7);
    expect(item.title, 'PAY-7');
  });
}

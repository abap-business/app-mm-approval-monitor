# Approval Monitor

**[Open the browser demo](https://abap-business.github.io/app-mm-approval-monitor/)** · No SAP login required.

Find aging dialog work items for purchase orders and distinguish actual agents from unassigned tasks. READY, SELECTED, STARTED and WAITING are open. Blank agents are shown explicitly. Use YYYYMMDD.

Change **As of (YYYYMMDD)** to `20260621` and choose **Review queue**.
The result starts with **Open items: 3**. Edit individual source rows or mark
rows to remove. **Example** restores the original inputs. Only use sample data
in the browser. Refreshing clears the page. No postings are made.

## Scope

Current READY, SELECTED, STARTED and WAITING dialog items linked to BUS2012. Age uses creation date. The date is an age reference, not a reconstruction of past status. An empty actual agent does not identify possible approvers. Filter to the approval task IDs in your workflow.

## Install with abapGit

Install [abap2UI5](https://github.com/abap2UI5/abap2UI5) and
[abap-mm-approval-queue](https://github.com/abap-business/abap-mm-approval-queue) first.
Install this repository separately. Start `Z2UI5_CL_BUS_APQ` to use the sample.
The library vendors its read contract. No private dependencies are needed.

For SAP data, supply an authorized `zif_bus_apq_reader` implementation and
the exact scope described in the library README. Call `load` before navigation.
The app works with a snapshot of up to 500 rows. Test permissions, scope
and field mapping in your system. The [test](src/z2ui5_cl_bus_apq.clas.testclasses.abap)
uses a memory reader.

```abap
DATA(app) = NEW z2ui5_cl_bus_apq( ).
DATA(error) = app->load( reader = reader scope = scope param = `20260618` option = `3` ).
IF error IS INITIAL.
  client->nav_app_call( app ).
ELSE.
  client->message_box_display( error ).
ENDIF.
```

## Browser build

Use Node.js 22 and Git. Run `npm ci` and `npm run check` at the root.
The site uses the [PDF editor](https://github.com/abap-documents/app-pdf-form-editor)
bootstrap (MIT, see web/LICENSE). OpenUI5 loads from its CDN.
CI runs app unit tests and Chromium checks before deploying from main.

```sh
cd web
npm ci
npm run build
npx playwright install chromium
npm test
npm run serve
```

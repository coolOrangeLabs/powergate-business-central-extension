// What powerGate's Entra app needs beyond D365 AUTOMATION to use this extension's API: assign it on
// the Microsoft Entra Applications page, beside D365 AUTOMATION.
permissionset 50100 "PG POWERGATE API"
{
    Caption = 'powerGate API';
    Assignable = true;

    Permissions =
        tabledata Item = RIMD,
        tabledata "Item Unit of Measure" = RIMD,
        tabledata "Item Attribute" = R,
        tabledata "Item Attribute Value" = RIMD,
        tabledata "Item Attribute Value Mapping" = RIMD,
        tabledata "Record Link" = RIMD,
        tabledata "Tenant Media" = RIMD,
        tabledata "Production BOM Header" = RIMD,
        tabledata "Production BOM Line" = RIMD,
        tabledata Vendor = R,
        tabledata "Routing Link" = R,
        tabledata "Gen. Product Posting Group" = R,
        tabledata "Inventory Posting Group" = R,
        table "PG Item Attribute Buffer" = X,
        table "PG Item Link Buffer" = X,
        table "PG Item Picture Buffer" = X,
        page "PG Items API" = X,
        page "PG Item Attributes API" = X,
        page "PG Item Links API" = X,
        page "PG Item Picture API" = X,
        page "PG Production BOMs API" = X,
        page "PG Production BOM Lines API" = X,
        page "PG RoutingLinks API" = X,
        page "PG GenProductPostingGroups API" = X,
        page "PG InventoryPostingGroups API" = X,
        page "PG powerGate Setup" = X,
        codeunit "PG Item Attribute Mgt" = X,
        codeunit "PG Item Link Mgt" = X,
        codeunit "PG Item Picture Mgt" = X,
        codeunit "PG Production BOM Mgt" = X;
}

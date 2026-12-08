// api/coolorange/powergate/v1.0/companies({id})/items: an item with what powerGate reads and writes
// beyond API v2.0 - replenishment, vendor, posting groups, its production BOM - and, to $expand in the same call,
// its attributes, record links, picture, variants and assembly BOM. Keyed by the item's SystemId; filter by number to find one.
page 50100 "PG Items API"
{
    PageType = API;
    APIPublisher = 'coolorange';
    APIGroup = 'powergate';
    APIVersion = 'v1.0';
    EntityName = 'item';
    EntitySetName = 'items';
    EntityCaption = 'Item';
    EntitySetCaption = 'Items';
    SourceTable = Item;
    ODataKeyFields = SystemId;
    DelayedInsert = true;
    DeleteAllowed = false;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Records)
            {
                field(id; Rec.SystemId) { Caption = 'Id'; Editable = false; }
                field(number; Rec."No.") { Caption = 'No.'; }
                field(description; Rec.Description) { Caption = 'Description'; }
                field(description2; Rec."Description 2") { Caption = 'Description 2'; }
                field(type; Rec.Type) { Caption = 'Type'; }
                field(blocked; Rec.Blocked) { Caption = 'Blocked'; }
                field(baseUnitOfMeasure; BaseUnitOfMeasure)
                {
                    Caption = 'Base Unit of Measure';
                    trigger OnValidate()
                    begin
                        BaseUnitOfMeasureSet := true;
                    end;
                }
                field(itemCategoryCode; Rec."Item Category Code") { Caption = 'Item Category Code'; }
                field(inventoryPostingGroup; Rec."Inventory Posting Group") { Caption = 'Inventory Posting Group'; }
                field(genProdPostingGroup; Rec."Gen. Prod. Posting Group") { Caption = 'Gen. Prod. Posting Group'; }
                field(replenishmentSystem; Rec."Replenishment System") { Caption = 'Replenishment System'; }
                field(vendorNumber; Rec."Vendor No.") { Caption = 'Vendor No.'; }
                field(vendorName; VendorName) { Caption = 'Vendor Name'; Editable = false; }
                field(vendorItemNumber; Rec."Vendor Item No.") { Caption = 'Vendor Item No.'; }
                field(productionBomNumber; Rec."Production BOM No.") { Caption = 'Production BOM No.'; }
                field(routingNumber; Rec."Routing No.") { Caption = 'Routing No.'; }
                field(assemblyPolicy; Rec."Assembly Policy") { Caption = 'Assembly Policy'; }
                field(assemblyBom; Rec."Assembly BOM") { Caption = 'Assembly BOM'; Editable = false; }
                field(netWeight; Rec."Net Weight") { Caption = 'Net Weight'; }
                field(grossWeight; Rec."Gross Weight") { Caption = 'Gross Weight'; }
                field(unitPrice; Rec."Unit Price") { Caption = 'Unit Price'; }
                field(unitCost; Rec."Unit Cost") { Caption = 'Unit Cost'; }
                field(inventory; Rec.Inventory) { Caption = 'Inventory'; Editable = false; }
                field(lastModifiedDateTime; Rec.SystemModifiedAt) { Caption = 'Last Modified Date Time'; Editable = false; }
                part(attributes; "PG Item Attributes API")
                {
                    Caption = 'Attributes';
                    EntityName = 'itemAttribute';
                    EntitySetName = 'itemAttributes';
                    SubPageLink = "Item Id" = field(SystemId);
                }
                part(links; "PG Item Links API")
                {
                    Caption = 'Links';
                    EntityName = 'itemLink';
                    EntitySetName = 'itemLinks';
                    SubPageLink = "Item Id" = field(SystemId);
                }
                part(variants; "PG Item Variants API")
                {
                    Caption = 'Variants';
                    EntityName = 'itemVariant';
                    EntitySetName = 'itemVariants';
                    SubPageLink = "Item No." = field("No.");
                }
                part(assemblyBomComponents; "PG Assembly BOM API")
                {
                    Caption = 'Assembly BOM';
                    EntityName = 'assemblyBomComponent';
                    EntitySetName = 'assemblyBomComponents';
                    SubPageLink = "Parent Item No." = field("No.");
                }
                part(picture; "PG Item Picture API")
                {
                    Caption = 'Picture';
                    EntityName = 'itemPicture';
                    EntitySetName = 'itemPictures';
                    Multiplicity = ZeroOrOne;
                    SubPageLink = "Item Id" = field(SystemId);
                }
            }
        }
    }

    var
        BaseUnitOfMeasure: Code[10];
        BaseUnitOfMeasureSet: Boolean;
        VendorName: Text[100];

    trigger OnAfterGetRecord()
    var
        Vendor: Record Vendor;
    begin
        BaseUnitOfMeasure := Rec."Base Unit of Measure";
        BaseUnitOfMeasureSet := false;
        VendorName := '';
        if Rec."Vendor No." <> '' then
            if Vendor.Get(Rec."Vendor No.") then
                VendorName := Vendor.Name;
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        BaseUnitOfMeasure := '';
        BaseUnitOfMeasureSet := false;
        VendorName := '';
    end;

    // The base unit of measure is set once the item exists: validating it creates the Item Unit of Measure, which
    // needs the item's number, and a new item may take its number from a number series on insert.
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Rec.Insert(true);
        ApplyBaseUnitOfMeasure();
        exit(false);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        ApplyBaseUnitOfMeasure();
    end;

    local procedure ApplyBaseUnitOfMeasure()
    begin
        if not BaseUnitOfMeasureSet then
            exit;
        if Rec."Base Unit of Measure" <> BaseUnitOfMeasure then begin
            Rec.Validate("Base Unit of Measure", BaseUnitOfMeasure);
            Rec.Modify(true);
        end;
        BaseUnitOfMeasureSet := false;
    end;
}

// api/coolorange/powergate/v1.0/companies({id})/assemblyBomComponents, also reached as
// items({id})/assemblyBomComponents: the components of an item's assembly BOM (table BOM Component). API v2.0 has
// no assembly BOMs. A new component without a line number takes the last + 10000. Fields are validated in the page's
// order, so the parent and the type come before the number. Keyed by SystemId; filter by parentItemNumber.
page 50114 "PG Assembly BOM API"
{
    PageType = API;
    APIPublisher = 'coolorange';
    APIGroup = 'powergate';
    APIVersion = 'v1.0';
    EntityName = 'assemblyBomComponent';
    EntitySetName = 'assemblyBomComponents';
    EntityCaption = 'Assembly BOM Component';
    EntitySetCaption = 'Assembly BOM Components';
    SourceTable = "BOM Component";
    ODataKeyFields = SystemId;
    DelayedInsert = true;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Records)
            {
                field(id; Rec.SystemId) { Caption = 'Id'; Editable = false; }
                field(parentItemNumber; Rec."Parent Item No.") { Caption = 'Parent Item No.'; }
                field(lineNumber; Rec."Line No.") { Caption = 'Line No.'; }
                field(type; Rec.Type) { Caption = 'Type'; }
                field(number; Rec."No.") { Caption = 'No.'; }
                field(variantCode; Rec."Variant Code") { Caption = 'Variant Code'; }
                field(description; Rec.Description) { Caption = 'Description'; }
                field(quantityPer; Rec."Quantity per") { Caption = 'Quantity per'; }
                field(unitOfMeasureCode; Rec."Unit of Measure Code") { Caption = 'Unit of Measure Code'; }
                field(position; Rec.Position) { Caption = 'Position'; }
                field(position2; Rec."Position 2") { Caption = 'Position 2'; }
                field(position3; Rec."Position 3") { Caption = 'Position 3'; }
                field(installedInItemNumber; Rec."Installed in Item No.") { Caption = 'Installed in Item No.'; }
                field(lastModifiedDateTime; Rec.SystemModifiedAt) { Caption = 'Last Modified Date Time'; Editable = false; }
            }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        AssemblyBOMMgt: Codeunit "PG Assembly BOM Mgt";
    begin
        if Rec."Line No." = 0 then
            Rec."Line No." := AssemblyBOMMgt.NextLineNo(Rec."Parent Item No.");
        Rec.Insert(true);
        exit(false);
    end;
}

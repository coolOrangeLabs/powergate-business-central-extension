// api/coolorange/powergate/v1.0/companies({id})/productionBomLines, also reached as
// productionBoms({id})/lines: the lines of every version of a production BOM - the BOM itself is version ''.
// A new line without a line number takes the last + 10000. Fields are validated in the page's order, so type
// comes before number. Keyed by SystemId.
page 50105 "PG Production BOM Lines API"
{
    PageType = API;
    APIPublisher = 'coolorange';
    APIGroup = 'powergate';
    APIVersion = 'v1.0';
    EntityName = 'productionBomLine';
    EntitySetName = 'productionBomLines';
    EntityCaption = 'Production BOM Line';
    EntitySetCaption = 'Production BOM Lines';
    SourceTable = "Production BOM Line";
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
                field(productionBomNumber; Rec."Production BOM No.") { Caption = 'Production BOM No.'; }
                field(versionCode; Rec."Version Code") { Caption = 'Version Code'; }
                field(lineNumber; Rec."Line No.") { Caption = 'Line No.'; }
                field(type; Rec.Type) { Caption = 'Type'; }
                field(number; Rec."No.") { Caption = 'No.'; }
                field(description; Rec.Description) { Caption = 'Description'; }
                field(quantityPer; Rec."Quantity per") { Caption = 'Quantity per'; }
                field(unitOfMeasureCode; Rec."Unit of Measure Code") { Caption = 'Unit of Measure Code'; }
                field(routingLinkCode; Rec."Routing Link Code") { Caption = 'Routing Link Code'; }
                field(position; Rec.Position) { Caption = 'Position'; }
                field(position2; Rec."Position 2") { Caption = 'Position 2'; }
                field(position3; Rec."Position 3") { Caption = 'Position 3'; }
                field(scrapPercent; Rec."Scrap %") { Caption = 'Scrap %'; }
                field(lastModifiedDateTime; Rec.SystemModifiedAt) { Caption = 'Last Modified Date Time'; Editable = false; }
            }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        BOMMgt: Codeunit "PG Production BOM Mgt";
    begin
        if Rec."Line No." = 0 then
            Rec."Line No." := BOMMgt.NextLineNo(Rec."Production BOM No.", Rec."Version Code");
        Rec.Insert(true);
        exit(false);
    end;
}

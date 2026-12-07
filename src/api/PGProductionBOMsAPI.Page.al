// api/coolorange/powergate/v1.0/companies({id})/productionBoms: production BOM headers, with their
// lines to $expand. API v2.0 has no production BOMs. Keyed by SystemId; filter by number to find one.
page 50104 "PG Production BOMs API"
{
    PageType = API;
    APIPublisher = 'coolorange';
    APIGroup = 'powergate';
    APIVersion = 'v1.0';
    EntityName = 'productionBom';
    EntitySetName = 'productionBoms';
    EntityCaption = 'Production BOM';
    EntitySetCaption = 'Production BOMs';
    SourceTable = "Production BOM Header";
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
                field(unitOfMeasureCode; Rec."Unit of Measure Code") { Caption = 'Unit of Measure Code'; }
                field(status; Rec.Status) { Caption = 'Status'; }
                field(versionNumbers; Rec."Version Nos.") { Caption = 'Version Nos.'; }
                field(lastModifiedDateTime; Rec.SystemModifiedAt) { Caption = 'Last Modified Date Time'; Editable = false; }
                part(lines; "PG Production BOM Lines API")
                {
                    Caption = 'Lines';
                    EntityName = 'productionBomLine';
                    EntitySetName = 'productionBomLines';
                    SubPageLink = "Production BOM No." = field("No.");
                }
            }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Rec.Insert(true);
        exit(false);
    end;
}

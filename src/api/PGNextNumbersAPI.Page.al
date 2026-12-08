// api/coolorange/powergate/v1.0/companies({id})/nextNumbers: draws the next numbers of a No. Series, the way
// Business Central does it for a new record - through the No. Series codeunit, so two callers never get the same
// number. POST { "seriesCode": "ITEM" } answers number; with "count": n (1 to 100) it draws n numbers and answers the
// first as number and all of them, comma-separated, as numbers. Nothing is stored; a read answers nothing.
page 50116 "PG Next Numbers API"
{
    PageType = API;
    APIPublisher = 'coolorange';
    APIGroup = 'powergate';
    APIVersion = 'v1.0';
    EntityName = 'nextNumber';
    EntitySetName = 'nextNumbers';
    EntityCaption = 'Next Number';
    EntitySetCaption = 'Next Numbers';
    SourceTable = "PG Number Buffer";
    SourceTableTemporary = true;
    ODataKeyFields = "Series Code";
    DelayedInsert = true;
    ModifyAllowed = false;
    DeleteAllowed = false;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Records)
            {
                field(seriesCode; Rec."Series Code") { Caption = 'Series Code'; }
                field("count"; Rec."Count") { Caption = 'Count'; }
                field(number; Rec.Number) { Caption = 'Number'; Editable = false; }
                field(numbers; Rec.Numbers) { Caption = 'Numbers'; Editable = false; }
                field(description; Rec.Description) { Caption = 'Description'; Editable = false; }
            }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        NumberMgt: Codeunit "PG Number Mgt";
    begin
        NumberMgt.Draw(Rec);
        exit(true);
    end;
}

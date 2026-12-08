// api/coolorange/powergate/v1.0/companies({id})/itemVariants, also reached as items({id})/itemVariants: an item's
// variants (table Item Variant), to $expand with the item in one call. Keyed by SystemId; filter by itemNumber and
// code to find one. A variant is created under its item (POST items({id})/itemVariants) or with itemNumber set.
page 50115 "PG Item Variants API"
{
    PageType = API;
    APIPublisher = 'coolorange';
    APIGroup = 'powergate';
    APIVersion = 'v1.0';
    EntityName = 'itemVariant';
    EntitySetName = 'itemVariants';
    EntityCaption = 'Item Variant';
    EntitySetCaption = 'Item Variants';
    SourceTable = "Item Variant";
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
                field(itemNumber; Rec."Item No.") { Caption = 'Item No.'; }
                field(code; Rec.Code) { Caption = 'Code'; }
                field(description; Rec.Description) { Caption = 'Description'; }
                field(description2; Rec."Description 2") { Caption = 'Description 2'; }
                field(blocked; Rec.Blocked) { Caption = 'Blocked'; }
                field(lastModifiedDateTime; Rec.SystemModifiedAt) { Caption = 'Last Modified Date Time'; Editable = false; }
            }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Rec.Insert(true);
        exit(false);
    end;
}

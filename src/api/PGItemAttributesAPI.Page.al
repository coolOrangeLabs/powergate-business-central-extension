// items({id})/attributes: an item's attribute values by attribute name. POST sets a value (an upsert:
// the item's current value of that attribute is replaced), PATCH changes it, DELETE removes the attribute from the
// item. Reached only through its item: a read without the item's id answers nothing.
page 50101 "PG Item Attributes API"
{
    PageType = API;
    APIPublisher = 'coolorange';
    APIGroup = 'powergate';
    APIVersion = 'v1.0';
    EntityName = 'itemAttribute';
    EntitySetName = 'itemAttributes';
    EntityCaption = 'Item Attribute';
    EntitySetCaption = 'Item Attributes';
    SourceTable = "PG Item Attribute Buffer";
    SourceTableTemporary = true;
    ODataKeyFields = "Item Id", Name;
    DelayedInsert = true;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Records)
            {
                field(itemId; Rec."Item Id") { Caption = 'Item Id'; }
                field(name; Rec.Name) { Caption = 'Name'; }
                field(value; Rec.Value) { Caption = 'Value'; }
                field(itemNumber; Rec."Item No.") { Caption = 'Item No.'; Editable = false; }
                field(attributeType; Rec."Attribute Type") { Caption = 'Attribute Type'; Editable = false; }
                field(unitOfMeasure; Rec."Unit of Measure") { Caption = 'Unit of Measure'; Editable = false; }
            }
        }
    }

    var
        AttributeMgt: Codeunit "PG Item Attribute Mgt";
        LoadedFilter: Text;

    trigger OnFindRecord(Which: Text): Boolean
    begin
        LoadForFilter();
        exit(Rec.Find(Which));
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        AttributeMgt.SetValue(Rec."Item Id", Rec.Name, Rec.Value);
        AttributeMgt.Describe(Rec);
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        AttributeMgt.SetValue(Rec."Item Id", Rec.Name, Rec.Value);
        AttributeMgt.Describe(Rec);
        exit(true);
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        AttributeMgt.RemoveValue(Rec."Item Id", Rec.Name);
        exit(true);
    end;

    // A read with $expand may reuse this page for every item of the answer: the rows are loaded again whenever
    // the item filter changes.
    local procedure LoadForFilter()
    var
        ItemIdFilter: Text;
        CallerView: Text;
        ParentItemId: Guid;
    begin
        ItemIdFilter := Rec.GetFilter("Item Id");
        if ItemIdFilter = LoadedFilter then
            exit;
        LoadedFilter := ItemIdFilter;
        CallerView := Rec.GetView();
        Rec.Reset();
        Rec.DeleteAll();
        if Evaluate(ParentItemId, ItemIdFilter) then
            AttributeMgt.LoadItem(ParentItemId, Rec);
        Rec.SetView(CallerView);
    end;
}

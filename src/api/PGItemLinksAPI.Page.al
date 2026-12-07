// items({id})/links: an item's record links by description. POST sets a link (an upsert: the URL of
// the item's link with that description is replaced), PATCH changes it, DELETE removes it. Reached only through
// its item: a read without the item's id answers nothing.
page 50102 "PG Item Links API"
{
    PageType = API;
    APIPublisher = 'coolorange';
    APIGroup = 'powergate';
    APIVersion = 'v1.0';
    EntityName = 'itemLink';
    EntitySetName = 'itemLinks';
    EntityCaption = 'Item Link';
    EntitySetCaption = 'Item Links';
    SourceTable = "PG Item Link Buffer";
    SourceTableTemporary = true;
    ODataKeyFields = "Item Id", Description;
    DelayedInsert = true;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Records)
            {
                field(itemId; Rec."Item Id") { Caption = 'Item Id'; }
                field(description; Rec.Description) { Caption = 'Description'; }
                field(url; Rec.Url) { Caption = 'URL'; }
                field(itemNumber; Rec."Item No.") { Caption = 'Item No.'; Editable = false; }
                field(linkId; Rec."Link Id") { Caption = 'Link Id'; Editable = false; }
            }
        }
    }

    var
        LinkMgt: Codeunit "PG Item Link Mgt";
        LoadedFilter: Text;

    trigger OnFindRecord(Which: Text): Boolean
    begin
        LoadForFilter();
        exit(Rec.Find(Which));
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Rec."Link Id" := LinkMgt.SetLink(Rec."Item Id", Rec.Description, Rec.Url);
        LinkMgt.Describe(Rec);
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Rec."Link Id" := LinkMgt.SetLink(Rec."Item Id", Rec.Description, Rec.Url);
        LinkMgt.Describe(Rec);
        exit(true);
    end;

    trigger OnDeleteRecord(): Boolean
    begin
        LinkMgt.RemoveLink(Rec."Item Id", Rec.Description);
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
            LinkMgt.LoadItem(ParentItemId, Rec);
        Rec.SetView(CallerView);
    end;
}

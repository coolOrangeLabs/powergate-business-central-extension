// items({id})/picture: the item's picture. GET .../picture/pictureContent reads its bytes; PATCH
// .../picture/pictureContent with the bytes and If-Match: * replaces it (no bytes remove it).
page 50103 "PG Item Picture API"
{
    PageType = API;
    APIPublisher = 'coolorange';
    APIGroup = 'powergate';
    APIVersion = 'v1.0';
    EntityName = 'itemPicture';
    EntitySetName = 'itemPictures';
    EntityCaption = 'Item Picture';
    EntitySetCaption = 'Item Pictures';
    SourceTable = "PG Item Picture Buffer";
    SourceTableTemporary = true;
    ODataKeyFields = "Item Id";
    InsertAllowed = false;
    DeleteAllowed = false;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Records)
            {
                field(itemId; Rec."Item Id") { Caption = 'Item Id'; Editable = false; }
                field(itemNumber; Rec."Item No.") { Caption = 'Item No.'; Editable = false; }
                field(mimeType; Rec."Mime Type") { Caption = 'Mime Type'; Editable = false; }
                field(width; Rec.Width) { Caption = 'Width'; Editable = false; }
                field(height; Rec.Height) { Caption = 'Height'; Editable = false; }
                field(pictureContent; Rec.Content) { Caption = 'Picture Content'; }
            }
        }
    }

    var
        PictureMgt: Codeunit "PG Item Picture Mgt";
        LoadedFilter: Text;

    // A read with $expand may reuse this page for every item of the answer: the picture is loaded again whenever
    // the item filter changes.
    trigger OnFindRecord(Which: Text): Boolean
    var
        ItemIdFilter: Text;
        CallerView: Text;
        ParentItemId: Guid;
    begin
        ItemIdFilter := Rec.GetFilter("Item Id");
        if ItemIdFilter <> LoadedFilter then begin
            LoadedFilter := ItemIdFilter;
            CallerView := Rec.GetView();
            Rec.Reset();
            Rec.DeleteAll();
            if Evaluate(ParentItemId, ItemIdFilter) then
                PictureMgt.Load(ParentItemId, Rec);
            Rec.SetView(CallerView);
        end;
        exit(Rec.Find(Which));
    end;

    trigger OnModifyRecord(): Boolean
    begin
        PictureMgt.Save(Rec);
        exit(true);
    end;
}

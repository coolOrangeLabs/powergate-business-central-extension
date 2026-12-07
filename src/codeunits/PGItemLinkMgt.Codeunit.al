// Reads and writes an item's record links (Type Link) for the API page items({id})/links. A link is
// known by its description: writing a description the item has replaces that link's URL, an empty URL removes it.
// "Link ID" is AutoIncrement, so Business Central numbers a new link on Insert (numbering it here as the last + 1
// gave two links written side by side the same number). Record Link is one table for every company and an
// item's RecordId does not name the company, so every read, write and delete is filtered to this company (FilterLinks).
codeunit 50111 "PG Item Link Mgt"
{
    Access = Internal;

    var
        UnknownItemErr: Label 'There is no item with the id %1.', Comment = '%1 = the item''s SystemId';

    procedure LoadItem(ItemId: Guid; var Buffer: Record "PG Item Link Buffer" temporary)
    var
        Item: Record Item;
        RecordLink: Record "Record Link";
    begin
        if not Item.GetBySystemId(ItemId) then
            exit;
        FilterLinks(Item, RecordLink);
        if RecordLink.FindSet() then
            repeat
                Buffer.Init();
                Buffer."Item Id" := ItemId;
                Buffer."Item No." := Item."No.";
                Buffer.Description := RecordLink.Description;
                Buffer.Url := RecordLink.URL1;
                Buffer."Link Id" := RecordLink."Link ID";
                if Buffer.Insert() then;
            until RecordLink.Next() = 0;
    end;

    procedure SetLink(ItemId: Guid; Description: Text[250]; Url: Text[2048]): Integer
    var
        Item: Record Item;
        RecordLink: Record "Record Link";
    begin
        GetItem(ItemId, Item);
        if Url = '' then begin
            RemoveLink(ItemId, Description);
            exit(0);
        end;

        FilterLinks(Item, RecordLink);
        RecordLink.SetRange(Description, Description);
        if RecordLink.FindFirst() then begin
            if RecordLink.URL1 <> Url then begin
                RecordLink.URL1 := Url;
                RecordLink."User ID" := CopyStr(UserId(), 1, MaxStrLen(RecordLink."User ID"));
                RecordLink.Modify();
            end;
            exit(RecordLink."Link ID");
        end;

        RecordLink.Init();
        RecordLink."Record ID" := Item.RecordId();
        RecordLink.Type := RecordLink.Type::Link;
        RecordLink.Company := CopyStr(CompanyName(), 1, MaxStrLen(RecordLink.Company));
        RecordLink.Created := CurrentDateTime();
        RecordLink."User ID" := CopyStr(UserId(), 1, MaxStrLen(RecordLink."User ID"));
        RecordLink.Description := Description;
        RecordLink.URL1 := Url;
        RecordLink.Insert();
        exit(RecordLink."Link ID");
    end;

    // Fills the item's number of a written row.
    procedure Describe(var Buffer: Record "PG Item Link Buffer" temporary)
    var
        Item: Record Item;
    begin
        if Item.GetBySystemId(Buffer."Item Id") then
            Buffer."Item No." := Item."No.";
    end;

    procedure RemoveLink(ItemId: Guid; Description: Text[250])
    var
        Item: Record Item;
        RecordLink: Record "Record Link";
    begin
        GetItem(ItemId, Item);
        FilterLinks(Item, RecordLink);
        RecordLink.SetRange(Description, Description);
        RecordLink.DeleteAll();
    end;

    // The item's links of this company: Record Link is shared by all companies, and an item's RecordId (table and
    // primary key) is the same in each.
    local procedure FilterLinks(Item: Record Item; var RecordLink: Record "Record Link")
    begin
        RecordLink.SetRange("Record ID", Item.RecordId());
        RecordLink.SetRange(Type, RecordLink.Type::Link);
        RecordLink.SetRange(Company, CopyStr(CompanyName(), 1, MaxStrLen(RecordLink.Company)));
    end;

    local procedure GetItem(ItemId: Guid; var Item: Record Item)
    begin
        if not Item.GetBySystemId(ItemId) then
            Error(UnknownItemErr, ItemId);
    end;
}

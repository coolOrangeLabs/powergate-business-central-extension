// Moves an item's picture between its Picture media set and the API page items({id})/picture.
// Writing replaces the picture; writing no bytes removes it.
codeunit 50112 "PG Item Picture Mgt"
{
    Access = Internal;

    var
        UnknownItemErr: Label 'There is no item with the id %1.', Comment = '%1 = the item''s SystemId';

    procedure Load(ItemId: Guid; var Buffer: Record "PG Item Picture Buffer" temporary)
    var
        Item: Record Item;
        TenantMedia: Record "Tenant Media";
    begin
        if not Item.GetBySystemId(ItemId) then
            exit;
        Buffer.Init();
        Buffer."Item Id" := ItemId;
        Buffer."Item No." := Item."No.";
        if Item.Picture.Count() > 0 then
            if TenantMedia.Get(Item.Picture.Item(1)) then begin
                TenantMedia.CalcFields(Content);
                Buffer.Content := TenantMedia.Content;
                Buffer."Mime Type" := TenantMedia."Mime Type";
                Buffer.Width := TenantMedia.Width;
                Buffer.Height := TenantMedia.Height;
            end;
        Buffer.Insert();
    end;

    procedure Save(var Buffer: Record "PG Item Picture Buffer" temporary)
    var
        Item: Record Item;
        Bytes: InStream;
        Index: Integer;
    begin
        if not Item.GetBySystemId(Buffer."Item Id") then
            Error(UnknownItemErr, Buffer."Item Id");
        for Index := Item.Picture.Count() downto 1 do
            Item.Picture.Remove(Item.Picture.Item(Index));

        // No CalcFields here: on the temporary record it would read back the stored, old Blob and drop the bytes the
        // PATCH just set.
        if Buffer.Content.HasValue() then begin
            Buffer.Content.CreateInStream(Bytes);
            Item.Picture.ImportStream(Bytes, Item."No.");
        end;
        Item.Modify(true);
    end;
}

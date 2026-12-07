// Reads and writes an item's attribute values for the API page items({id})/attributes. Replaces the
// 1.0 codeunit ItemAttributes; unlike it, it never deletes an Item Attribute Value another item may share, refuses
// an attribute or option value that does not exist, and an empty value removes the attribute from the item.
codeunit 50110 "PG Item Attribute Mgt"
{
    Access = Internal;

    var
        UnknownItemErr: Label 'There is no item with the id %1.', Comment = '%1 = the item''s SystemId';
        UnknownAttributeErr: Label 'There is no item attribute named "%1".', Comment = '%1 = attribute name';
        BlockedAttributeErr: Label 'The item attribute "%1" is blocked.', Comment = '%1 = attribute name';
        UnknownOptionErr: Label '"%1" is not a value of the option attribute "%2".', Comment = '%1 = value, %2 = attribute name';

    procedure LoadItem(ItemId: Guid; var Buffer: Record "PG Item Attribute Buffer" temporary)
    var
        Item: Record Item;
        Mapping: Record "Item Attribute Value Mapping";
        Attribute: Record "Item Attribute";
        AttributeValue: Record "Item Attribute Value";
    begin
        if not Item.GetBySystemId(ItemId) then
            exit;
        Mapping.SetRange("Table ID", Database::Item);
        Mapping.SetRange("No.", Item."No.");
        if Mapping.FindSet() then
            repeat
                if Attribute.Get(Mapping."Item Attribute ID") and
                   AttributeValue.Get(Mapping."Item Attribute ID", Mapping."Item Attribute Value ID")
                then begin
                    Buffer.Init();
                    Buffer."Item Id" := ItemId;
                    Buffer."Item No." := Item."No.";
                    Buffer.Name := Attribute.Name;
                    Buffer.Value := AttributeValue.Value;
                    Buffer."Attribute Type" := Attribute.Type;
                    Buffer."Unit of Measure" := Attribute."Unit of Measure";
                    if Buffer.Insert() then;
                end;
            until Mapping.Next() = 0;
    end;

    procedure SetValue(ItemId: Guid; Name: Text[250]; NewValue: Text[250])
    var
        Item: Record Item;
        Attribute: Record "Item Attribute";
        AttributeValue: Record "Item Attribute Value";
        Mapping: Record "Item Attribute Value Mapping";
    begin
        GetItem(ItemId, Item);
        GetAttribute(Name, Attribute);
        if NewValue = '' then begin
            RemoveValue(ItemId, Name);
            exit;
        end;

        FindOrCreateValue(Attribute, NewValue, AttributeValue);

        if Mapping.Get(Database::Item, Item."No.", Attribute.ID) then begin
            if Mapping."Item Attribute Value ID" <> AttributeValue.ID then begin
                Mapping."Item Attribute Value ID" := AttributeValue.ID;
                Mapping.Modify(true);
            end;
        end else begin
            Mapping.Init();
            Mapping."Table ID" := Database::Item;
            Mapping."No." := Item."No.";
            Mapping."Item Attribute ID" := Attribute.ID;
            Mapping."Item Attribute Value ID" := AttributeValue.ID;
            Mapping.Insert(true);
        end;
    end;

    // Fills what a written row shows beside its name and value: the item's number, the attribute's type and unit.
    procedure Describe(var Buffer: Record "PG Item Attribute Buffer" temporary)
    var
        Item: Record Item;
        Attribute: Record "Item Attribute";
    begin
        if Item.GetBySystemId(Buffer."Item Id") then
            Buffer."Item No." := Item."No.";
        Attribute.SetRange(Name, Buffer.Name);
        if Attribute.FindFirst() then begin
            Buffer."Attribute Type" := Attribute.Type;
            Buffer."Unit of Measure" := Attribute."Unit of Measure";
        end;
    end;

    procedure RemoveValue(ItemId: Guid; Name: Text[250])
    var
        Item: Record Item;
        Attribute: Record "Item Attribute";
        Mapping: Record "Item Attribute Value Mapping";
    begin
        GetItem(ItemId, Item);
        GetAttribute(Name, Attribute);
        if Mapping.Get(Database::Item, Item."No.", Attribute.ID) then
            Mapping.Delete(true);
    end;

    local procedure FindOrCreateValue(Attribute: Record "Item Attribute"; NewValue: Text[250]; var AttributeValue: Record "Item Attribute Value")
    begin
        AttributeValue.SetRange("Attribute ID", Attribute.ID);
        AttributeValue.SetRange(Value, NewValue);
        if AttributeValue.FindFirst() then
            exit;
        if Attribute.Type = Attribute.Type::Option then
            Error(UnknownOptionErr, NewValue, Attribute.Name);

        AttributeValue.Init();
        AttributeValue."Attribute ID" := Attribute.ID;
        AttributeValue.Validate(Value, NewValue);
        AttributeValue.Insert(true);
    end;

    local procedure GetItem(ItemId: Guid; var Item: Record Item)
    begin
        if not Item.GetBySystemId(ItemId) then
            Error(UnknownItemErr, ItemId);
    end;

    local procedure GetAttribute(Name: Text[250]; var Attribute: Record "Item Attribute")
    begin
        Attribute.SetRange(Name, Name);
        if not Attribute.FindFirst() then
            Error(UnknownAttributeErr, Name);
        if Attribute.Blocked then
            Error(BlockedAttributeErr, Name);
    end;
}

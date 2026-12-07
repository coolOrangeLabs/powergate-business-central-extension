// The 1.0 web-service codeunits, kept in 2.0 so a customer's published web services keep answering while the
// powerGate App moves to the API pages. They go in 3.0.
#pragma warning disable AA0005, AA0139 // kept as 1.0 shipped it
codeunit 50149 ItemAttributes
{
    ObsoleteState = Pending;
    ObsoleteReason = 'Use the API page items({id})/attributes (api/coolorange/powergate/v1.0).';
    ObsoleteTag = '2.0';

    procedure SetItemAttribute(ItemNumber: Text; AttributeName: Text; AttributeValue: Text)
    var
        Attribute: Record "Item Attribute";
        Val: Record "Item Attribute Value";
        Map: Record "Item Attribute Value Mapping";
        Id: Integer;

    begin
        Clear(Attribute);
        Attribute.SetRange(Attribute.Name, AttributeName);
        if Attribute.FindFirst() then begin
            Clear(Map);
            Map.SetRange("No.", ItemNumber);
            Map.SetRange("Item Attribute ID", Attribute.ID);
            if Map.FindFirst() then begin
                Id := Map."Item Attribute Value ID";
                Map.Delete();

                Clear(Val);
                Val.SetRange(Val."Attribute ID", Attribute.ID);
                Val.SetRange(Val.ID, Id);
                if Val.FindFirst() then begin
                    Val.Delete();
                end;
            end
        end;

        Clear(Val);
        Val.Init();
        Val."Attribute ID" := Attribute.ID;
        Val.Value := AttributeValue;
        Val.Blocked := false;
        Val.Insert();

        Clear(Map);
        Map.Init();
        Map."No." := ItemNumber;
        Map."Item Attribute ID" := Attribute.ID;
        Map."Item Attribute Value ID" := Val.ID;
        Map."Table ID" := 27;
        Map.Insert();
    end;

    procedure GetItemAttributeValue(ItemNumber: Text; AttributeName: Text): Text
    var
        Attribute: Record "Item Attribute";
        Val: Record "Item Attribute Value";
        Map: Record "Item Attribute Value Mapping";
        Result: Text;

    begin
        Clear(Result);

        Attribute.SetRange(Attribute.Name, AttributeName);
        if Attribute.FindFirst() then begin
            Clear(Map);
            Map.SetRange("No.", ItemNumber);
            Map.SetRange("Item Attribute ID", Attribute.ID);
            if Map.FindFirst() then begin
                Clear(Val);
                Val.SetRange(Val."Attribute ID", Attribute.ID);
                Val.SetRange(Val.ID, Map."Item Attribute Value ID");
                if Val.FindFirst() then begin
                    Result := Val.Value;
                end;
            end
        end;

        exit(Result);
    end;

    procedure GetItemAttributes(ItemNumber: Text): Text
    var
        Attribute: Record "Item Attribute";
        Val: Record "Item Attribute Value";
        Map: Record "Item Attribute Value Mapping";
        JsonObj: JsonObject;
        Results: JsonArray;
        Result: Text;

    begin
        Clear(Result);
        Clear(Results);

        if Attribute.FindSet() then begin
            repeat
                Clear(Map);
                Map.SetRange("No.", ItemNumber);
                Map.SetRange("Item Attribute ID", Attribute.ID);
                if Map.FindFirst() then begin
                    Clear(Val);
                    Val.SetRange(Val."Attribute ID", Attribute.ID);
                    Val.SetRange(Val.ID, Map."Item Attribute Value ID");
                    if Val.FindFirst() then begin
                        Clear(JsonObj);
                        JsonObj.Add('itemNumber', ItemNumber);
                        JsonObj.Add('attribute', Attribute.Name);
                        JsonObj.Add('value', Val.Value);
                        Results.Add(JsonObj);
                    end;
                end;
            until Attribute.Next() = 0;
        end;

        Results.WriteTo(Result);
        exit(Result);
    end;

    procedure GetAllItemAttributes(): Text
    var
        Item: Record Item;
        Attribute: Record "Item Attribute";
        Map: Record "Item Attribute Value Mapping";
        Val: Record "Item Attribute Value";
        JsonObj: JsonObject;
        Results: JsonArray;
        Result: Text;
    begin
        Clear(Result);
        Clear(Results);

        if Attribute.FindSet() then begin
            repeat
                if Item.FindSet() then begin
                    repeat
                        Clear(Map);
                        Map.SetRange("No.", Item."No.");
                        Map.SetRange("Item Attribute ID", Attribute.ID);
                        if Map.FindFirst() then begin
                            Clear(Val);
                            Val.SetRange(Val."Attribute ID", Attribute.ID);
                            Val.SetRange(Val.ID, Map."Item Attribute Value ID");
                            if Val.FindFirst() then begin
                                Clear(JsonObj);
                                JsonObj.Add('itemNumber', Item."No.");
                                JsonObj.Add('attribute', Attribute.Name);
                                JsonObj.Add('value', Val.Value);
                                Results.Add(JsonObj);
                            end;
                        end;
                    until Item.Next() = 0;
                end;
            until Attribute.Next() = 0;
        end;

        Results.WriteTo(Result);
        exit(Result);
    end;
}

// The 1.0 web-service codeunits, kept in 2.0 so a customer's published web services keep answering while the
// powerGate App moves to the API pages. They go in 3.0.
#pragma warning disable AA0005, AA0139 // kept as 1.0 shipped it
codeunit 50150 ItemRecordLinks
{
    ObsoleteState = Pending;
    ObsoleteReason = 'Use the API page items({id})/links (api/coolorange/powergate/v1.0).';
    ObsoleteTag = '2.0';

    procedure GetLinkValue(ItemNumber: Text; Description: Text): Text
    var
        Item: Record Item;
        RecordLink: Record "Record Link";
        Result: Text;

    begin
        Item.Get(ItemNumber);

        RecordLink.SetRange("Record ID", Item.RecordId());
        RecordLink.SetRange("Description", Description);
        RecordLink.SetRange("Type", RecordLink.Type::Link);

        Clear(Result);

        if RecordLink.FindFirst() then begin
            Result := RecordLink."URL1";
        end;

        exit(Result);
    end;

    procedure GetLinks(ItemNumber: Text): Text
    var
        Item: Record Item;
        RecordLink: Record "Record Link";
        Result: Text;
        Results: JsonArray;
        Link: JsonObject;

    begin
        Item.Get(ItemNumber);

        RecordLink.SetRange("Record ID", Item.RecordId());
        RecordLink.SetRange("Type", RecordLink.Type::Link);

        Clear(Results);

        if RecordLink.FindSet() then begin
            repeat
                Clear(Link);
                Link.Add('itemNumber', ItemNumber);
                Link.Add('url', RecordLink."URL1");
                Link.Add('description', RecordLink.Description);
                Results.Add(Link);
            until RecordLink.Next() = 0;
        end;

        Results.WriteTo(Result);
        exit(Result);
    end;

    procedure GetAllLinks(): Text
    var
        Item: Record Item;
        RecordLink: Record "Record Link";
        Result: Text;
        Results: JsonArray;
        Link: JsonObject;

    begin
        Clear(Results);

        if Item.FindSet() then begin
            repeat
                Clear(RecordLink);

                RecordLink.SetRange("Record ID", Item.RecordId());
                RecordLink.SetRange("Type", RecordLink.Type::Link);

                if RecordLink.FindSet() then begin
                    repeat
                        Clear(Link);
                        Link.Add('itemNumber', Item."No.");
                        Link.Add('url', RecordLink."URL1");
                        Link.Add('description', RecordLink.Description);
                        Results.Add(Link);
                    until RecordLink.Next() = 0;
                end;
            until Item.Next() = 0;
        end;

        Results.WriteTo(Result);
        exit(Result);
    end;

    procedure SetLink(ItemNumber: Text; Description: Text; Url: Text)
    var
        Item: Record Item;
        RecordLink: Record "Record Link";
    begin
        Item.Get(ItemNumber);

        RecordLink.SetRange("Record ID", Item.RecordId());
        RecordLink.SetRange("Description", Description);
        RecordLink.SetRange("Type", RecordLink.Type::Link);

        if RecordLink.FindFirst() then begin
            RecordLink."URL1" := Url;
            RecordLink."User ID" := UserId;
            RecordLink.Modify();
        end
        else begin
            // "Link ID" is AutoIncrement: Business Central numbers the link on Insert. Numbering it here as the last + 1
            // gave two links written side by side the same number, and the second was refused.
            RecordLink.Init();
            RecordLink."Record ID" := Item.RecordId();
            RecordLink.Type := RecordLink.Type::Link;
            RecordLink.Company := CompanyName;
            RecordLink.Created := CurrentDateTime;
            RecordLink."User ID" := UserId;
            RecordLink.Description := Description;
            RecordLink."URL1" := Url;
            RecordLink.Insert();
        end;
    end;
}

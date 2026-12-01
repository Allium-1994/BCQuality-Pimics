table 50100 "Sample Vendor Item"
{
    fields
    {
        field(1; "Import No."; Code[20]) { }
        field(2; "Vendor Item No."; Text[50]) { }
    }
    keys
    {
        key(PK; "Import No.", "Vendor Item No.") { Clustered = true; }
    }
}

codeunit 50100 "Sample Vendor Item Lookup"
{
    procedure TryFindVendorItem(ImportNo: Code[20]; RawParentItemNo: Text): Boolean
    var
        VendorItem: Record "Sample Vendor Item";
        ParentItemNo: Text[50];
    begin
        // Matches the second primary key field type (Text[50]), preserving case
        // and full length so Record.Get finds mixed-case or >20-char keys.
        ParentItemNo := CopyStr(RawParentItemNo, 1, MaxStrLen(ParentItemNo));
        if ParentItemNo = '' then
            exit(false);

        exit(VendorItem.Get(ImportNo, ParentItemNo));
    end;
}

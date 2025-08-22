function structUnrol(sst)
    % Get the field names of the struct
    fields = fieldnames(sst);

    % Loop through each field and assign it as a variable in the workspace
    for i = 1:numel(fields)
        % Get the field name
        fieldName = fields{i};

        % Get the value corresponding to the field
        value = sst.(fieldName);

        % Dynamically create a variable with the field name
        assignin('caller', fieldName, value);
    end
end
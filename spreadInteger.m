function vec = spreadInteger(I, U)
    % Initialize the vector with zeros
    vec = zeros(U, 1);
    
    % Calculate the base value and remainder
    baseValue = floor(I / U);
    remainder = mod(I, U);
    
    % Assign the base value to all elements
    vec(:) = baseValue;
    
    % Distribute the remainder over the first 'remainder' elements
    vec(1:remainder) = vec(1:remainder) + 1;
end
function [P_proj] = projection(x1,x2,y1,y2,x3,y3,method,Refsphere)

     if method == "line"
        % Define the coordinates of the two points on the line
        P1 = [x1, y1];  % First point on the line
        P2 = [x2, y2];  % Second point on the line
        
        % Define the point to be projected onto the line
        P3 = [x3, y3];  % Point to project onto the line
        
        % Direction vector of the line (P2 - P1)
        d = P2 - P1;
        
        % Vector from P1 to P3
        P1_to_P3 = P3 - P1;
        
        % Projection scalar (t)
        t = dot(P1_to_P3, d) / dot(d, d);
        
        % Projection point on the line
        P_proj = P1 + t * d;

     elseif method == "rh"
            %Refsphere = referenceSphere('Earth');
            az_rhumb = azimuth(method, y1, x1, y2, x2, Refsphere);
            az_P1_P3 = azimuth(method, y1, x1, y3, x3, Refsphere);
            delta_az = az_P1_P3 - az_rhumb;

            % Cross-track distance from point to rhumb line
            xt_dist = distance(method, y3, x3, y1, x1, Refsphere) * sind(delta_az);
    
            % Along-track distance from P1 to projection point
            at_dist = distance(method, y1, x1, y3, x3, Refsphere) * cosd(delta_az);
   
            % Projected point is 'at_dist' along the rhumb line from P1
            [lat_proj, lon_proj] = reckon(method, y1, x1, at_dist, az_rhumb, Refsphere);
            P_proj = [lon_proj lat_proj];
  
     end
end
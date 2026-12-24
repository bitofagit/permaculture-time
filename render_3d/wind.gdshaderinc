// Sample the same moving front in the meadow, nursery and orchard.
// Use world metres and the weather animation clock, never shader TIME
// (a paused garden also pauses its gusts). Zero wind has zero deflection.
float front(vec2 point,vec2 flow,float seconds,float gust){
    vec2 dir=flow/max(length(flow),.01);
    float along=dot(point,dir);
    float across=dot(point,vec2(-dir.y,dir.x));
    float t=seconds*2.08-along*.88+.47*sin(across*.58);
    return .83+(.18+.19*min(gust,1.5))*(sin(t)+.37*sin(1.76*t+across*.54));
}

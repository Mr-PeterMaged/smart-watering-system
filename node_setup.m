%NODE_SETUP  Inputs for watering_node.slx: the first season in Bologna, as the node would measure it.
r = simulate_field(load_season('Bologna',2024),'forecast'); N = size(r.In,1); p = field_params(); node_in = timeseries(single(r.In),(0:N-1)');

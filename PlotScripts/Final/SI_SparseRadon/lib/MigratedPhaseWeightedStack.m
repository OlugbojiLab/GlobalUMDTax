function [pws, dm, fm] = MigratedPhaseWeightedStack(d, df, t, rayP)
% Migrated and phase-weighted stack, as in Fig. 7e of Olugboji et al. (2023) (their sparse_inverse_radon_data.m
% with migration = 1): raw (d) and filtered (df) RFs (np x nt) are moveout-corrected to zero slowness with
% migrateAndStackRF, using their reference model (H [31 34 0], Vp [6.4 8.1 8.0], Vs [3.85 4.5 4.3], target 2;
% q = 100.7), then pws_stack(raw_migrated, filtered_migrated). Output time axis is intercept time tau.
H = [31 34 0]; Vp = [6.4 8.1 8.0]; Vs = [3.85 4.5 4.3];
[~, dm] = migrateAndStackRF(d,  t, rayP, H, Vp, Vs, 2);
[~, fm] = migrateAndStackRF(df, t, rayP, H, Vp, Vs, 2);
pws = pws_stack(dm, fm);
end

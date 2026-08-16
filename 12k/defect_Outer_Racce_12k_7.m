filename = 'Outer_race_7inch_12k.mat'; % Change this for each file
fault_type = "OuterRace"; % "Normal", "InnerRace", "Ball", "OuterRace"
load_hp = 1; % 0 or 1
fault_size = 0.007; % 0.007, 0.014, or 0 for normal
sampling_rate = 12000; % 12000 or 48000
% ===============================================
% Load the file
data = load(filename);
% Define signal types - automatically handles missing BA_time
signals_info = {
'DE', 'X131_DE_time', 5.4152, 3.5848, 4.7135; % Drive End (6205)
'FE', 'X131_FE_time', 4.9469, 3.0530, 3.9874; % Fan End (6203)
'BA', 'X131_BA_time', 5.4152, 3.5848, 4.7135 % Base (optional)
};
% Motor parameters
if load_hp == 0
RPM = 1797;
else
RPM = 1772;
end
shaft_freq = RPM / 60;
% Initialize table
fileTable = table();
for i = 1:3
signal_type = signals_info{i,1};
signal_name = signals_info{i,2};
% Skip if this signal doesn't exist in the file
if ~isfield(data, signal_name)
continue; % Skip to next signal
end
% Get bearing specs and signal
BPFI = signals_info{i,3};
BPFO = signals_info{i,4};
BSF = signals_info{i,5};
signal = data.(signal_name);
% Calculate features
RMS_val = rms(signal);
Kurtosis_val = kurtosis(signal);
CrestFactor_val = max(abs(signal)) / RMS_val;
[psd, f] = pwelch(signal, [], [], [], sampling_rate);
[~, idx] = max(psd);
PeakFreq_val = f(idx);
% Calculate expected fault frequencies
expected_IR = BPFI * shaft_freq;
expected_OR = BPFO * shaft_freq;
expected_BF = BSF * shaft_freq;
% Add fault frequency match scores
IR_match = max(psd(f >= expected_IR-5 & f <= expected_IR+5));
OR_match = max(psd(f >= expected_OR-5 & f <= expected_OR+5));
BF_match = max(psd(f >= expected_BF-5 & f <= expected_BF+5));
if isempty(IR_match), IR_match = 0; end
if isempty(OR_match), OR_match = 0; end
if isempty(BF_match), BF_match = 0; end
% Create row
new_row = table(sampling_rate, fault_size, load_hp, fault_type,string(signal_type), ...
RMS_val, Kurtosis_val, CrestFactor_val, PeakFreq_val, ...
IR_match, OR_match, BF_match, ...
'VariableNames', {'SamplingRate', 'FaultSize', 'Load', 'FaultType','SignalType', ...
'RMS', 'Kurtosis', 'CrestFactor', 'PeakFreq', 'IR_Match', 'OR_Match','BF_Match'});
fileTable = [fileTable; new_row];
end
% Display results
disp(fileTable);

function [EEG_epoch] = func_segmentation_sheet(ALLEEG,savePath,markerPath,sheetName)

% savePath = 'E:\Backups\All Files\Genel\Is\2023\Tribikram\study Validation and Mood\data_output';
% markerPath = "none";
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% INPUT VARIABLES 
%
% ALLEEG = datasets loaded into EEGLAB's ALLEEG variable
% 
% savePath = directory in which you are going to save the segmented data
% variable (EEG_epoch) 
%
% markerPath = directory in which you'll load the event sheet. Type in
% "none" if you are not using an external data sheet. 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%




% initialize the storage for segmented datasets. 
EEG_epoch = struct();



% if there is valid path for the external event sheet 
if ~strcmp(markerPath,"none")
    % change dir to marker sheet's directory 
    cd(markerPath)
    % read event sheet as table 
    markerSheet = readtable(sheetName);
    % transform table to cell for efficient processing 
    markerSheet = table2cell(markerSheet);    
    
    % create duplicate of event type and latency 
    event_list_subj         = markerSheet(:,2);
    eeg_event_list_code         = markerSheet(:,4);
    event_list_tags         = markerSheet(:,5);
    
    % convert all to strings
    event_list_subj         = cellfun(@num2str,event_list_subj,'un',0);
    event_list_code         = cellfun(@num2str,eeg_event_list_code,'un',0);
    event_list_tags         = cellfun(@num2str,event_list_tags,'un',0);
end


% this variable is used for storing each of the event marker letters. once
% a letter has been stored (markerName_event_1), same letters that come after it will change the
% data field name as markerName_event2, markerName_event3... etc.)

for pi = 1:length(ALLEEG)
    storeEvents = struct();
    fprintf('\n******CURRENT PARTICIPANT: %s ******\n',ALLEEG(pi).setname); 
    fprintf('\n******PROGRESS %d of %d ******\n',pi,length(ALLEEG));     
    
    
    % INITIALIZE THE EPOCHED DATA STRUCTURE
    EEG_epoch(pi).A_subject  = ALLEEG(pi).setname;
    EEG_epoch(pi).A_srate    = ALLEEG(pi).srate;
    EEG_epoch(pi).A_chanlocs = ALLEEG(pi).chanlocs;
    samplingrate             = ALLEEG(pi).srate;
    
    
    % get subject number
    codeIndx                = regexp(EEG_epoch(pi).A_subject,'_');
    subjCode                = EEG_epoch(pi).A_subject(2:codeIndx-1);
    
    % find subject indices in the external marker sheet
    subjSheetIndex          = find(strcmp(event_list_subj,subjCode)).';
    
    event_list_letter_code  = event_list_code(subjSheetIndex);
    event_list_letter_tags  = event_list_tags(subjSheetIndex);
    
    
    % create duplicate of event type and latency 
    eeg_event_list_code         = {ALLEEG(pi).urevent.type}.';
    eeg_event_list_latency      = {ALLEEG(pi).urevent.latency}.';
    
    regIteration = 0; 
   

    howManyEvents = length(eeg_event_list_code);
    
    
    for eventi = 1:howManyEvents
        % a logical variable used for skipping to next markers if there is
        % no valid match
        skipToNextMarker = 0;
        

        
        % get current event from eeglab dataset, time point of the event, and its order on the
        % list
        currentEvent    = eeg_event_list_code{eventi};
        currentLatency  = eeg_event_list_latency{eventi};
        currentOrder    = eventi;
        
        
        % get current event, time point of the event, and its order on the
        % list
%         currentEvent    = ALLEEG(pi).urevent(eventi).type;
%         currentLatency  = ALLEEG(pi).urevent(eventi).latency;
%         currentOrder    = eventi;
        
        % check if this is a viable event (not 'continue','pause', or
        % 'condition 26' etc.        
        isEvent = ~isempty(strfind(currentEvent,'Trigger')) && ~isempty(strfind(currentEvent,'RS232'));  %#ok<*STREMP>        
        
        % if this is not a viable event, proceed to next event
        if ~isEvent
            disp('skipping, not an event')
            disp(currentEvent)
            continue
        end

        % extract the letter of event        
        apostropheIndex     = strfind(currentEvent,''''); %  find the first ' in event name and get the letter after it because events are named = 'RS232 Trigger: 98('b')'
        currentEvent        = currentEvent(apostropheIndex(1)+1);
        currentEvent        = lower( currentEvent ); 
        

        for matchi = 1:length(event_list_letter_code)
            
            % get event from marker 
            sheetEventFull          = event_list_letter_code{matchi};
            
            % get event code from sheet 
            codeIndx                = regexp(sheetEventFull,'_');
            sheetEventCode          = sheetEventFull(codeIndx(1)+1);     
            
            % match the current marker with the markers in markerSheet
            if strcmp(currentEvent,sheetEventCode)
                
                
%                 segmentLength = markerSheet{matchi,4} * (ALLEEG(pi).srate);  % multiply with sampling rate to get the time point necessary for epoch
%                 segmentCount = markerSheet{matchi,3} / markerSheet{matchi,4}; % get how many epochs there are for this condition
%                 markerLetter =  markerSheet{matchi,5};


                markerLetter  = sheetEventCode;

                
                % if this marker appears more than once, start to name the
                % data field as markerName_event2, markerName_event3 etc.
                if isfield(storeEvents,markerLetter)
                    storeEvents.(markerLetter) = storeEvents.(markerLetter)+1;                    
                else
                    storeEvents.(markerLetter) = 1;
                end    
                % generate code name that matches with the external event
                % sheet
                matchCodeName       = ['code_',currentEvent,'_',num2str(storeEvents.(markerLetter))];
                % get the index of current event from the external event
                % sheet
                eventCodeIndex      = find(strcmp(event_list_letter_code,matchCodeName)).';
                
                
                % if there is no such event in the external sheet,
                % terminate loop and move to next event
                if isempty(eventCodeIndex)
                    storeEvents.(markerLetter) = storeEvents.(markerLetter) - 1;
                    skipToNextMarker = 1;
                    break
                end
                
                % get the name of stimulus from event sheet
                conditionName       = event_list_letter_tags{eventCodeIndex};
                
                % remove file extensions from condition name 
                dotIndx                = regexp(conditionName,'\.');
                
                % get file extension to determine file type (audio or
                % image)
                fileExtension           = conditionName(dotIndx+1:end);
   
                conditionName           = conditionName(1:dotIndx-1);     
                % remove spaces from the condition name
                conditionName           = strrep(conditionName,' ','');                 
                
                % get 20 s epochs for audio and 5 s epochs for images 
                if strcmp(fileExtension,'wav')
                    epochduration       = 20; 
                    segmentduration     = 20;
                    conditionName       = ['audio_',conditionName];
                else
                    epochduration       = 5; 
                    segmentduration     = 5;                   
                    conditionName       = ['image_',conditionName];
                end
                
                segmentLength = segmentduration * samplingrate;  % multiply with sampling rate to get the time point necessary for epoch
                segmentCount  = epochduration / segmentduration;  % get how many epochs there are for this condition
                
                    

%                 conditionName       = cat(2,'event_',sheetEvent,'_',num2str(storeEvents.(markerLetter))); % get the condition name from markerSheet
                fprintf('\ncondition name: %s\n',conditionName)
                skipToNextMarker = 0;
                
                
                break
            % skip to next event if (i) no more markers to check remain AND (ii) current marker does not match any
            % of the valid markers we have on the markerSheet
            elseif matchi==length(event_list_letter_code) && ~strcmp(currentEvent,sheetEventCode)
                skipToNextMarker = 1;
                matchCodeName = 'none';
            end

        end
        
        % skip to next marker if there was no match in markers 
        if skipToNextMarker
            disp('skipping, no match was found')
            disp(matchCodeName)
            continue
        end
        
        
        currentData = [];
        % initiate segmentation for the current marker 
        for epochi = 1:segmentCount
            timeInterval = currentLatency+((segmentLength*(epochi-1)):((segmentLength*epochi)-1)); % get the time interval for the epoch 

            % print marker onset and time window to command window
            if max(timeInterval) > size(ALLEEG(pi).data,2)

                % abort segmentation if epochs are not bound within limits
                fprintf('\nepoch limit exceeds data length, aborting this segmentation!\n');
                break

            else
                %continue segmentation
                fprintf('\ncurrent marker: %s \n',conditionName);
                fprintf('current latency: %d \n',currentLatency);            
                fprintf('current time interval: %d to %d\n',min(timeInterval),max(timeInterval));

                % concatenate epochs on 3rd dimension 
                currentData = cat(3,ALLEEG(pi).data(:,timeInterval),currentData);        
            end

        end        
        
        

        if isfield(EEG_epoch,conditionName)
            % if this condition had a previously registered data,
            % concatenate the new one. each repeated ooccurence of the same event
            % will be stored at the 3rd dimension. 
            EEG_epoch(pi).(conditionName)=cat(3,EEG_epoch(pi).(conditionName),currentData);            
        else
            % if there is no prior registry, create this condition
            EEG_epoch(pi).(conditionName)= currentData;
        end
        
        
        
        

    end
end


% order field names for the 
EEG_epoch = orderfields(EEG_epoch);

% change dir to save path
cd(savePath);

% name of the segmented dataset variable as a file
segmentedData = 'seg_data.mat';
%% save EEG_psd_data 
save(segmentedData,'EEG_epoch','-v7.3');

% %% remove events below, most participants do not have these. 
% EEG_epoch = rmfield(EEG_epoch, 'write_audio_trigger_control_event_7');
% EEG_epoch = rmfield(EEG_epoch, 'podcast_1_pre_roll_trigger_event_2');



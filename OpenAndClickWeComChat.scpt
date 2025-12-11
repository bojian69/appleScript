-- 脚本名称: OpenAndClickWeComChat.scpt

set targetAppName to "WeCom"
set targetGroupName to "SEO支持" -- <--- 请替换为您要点击的群聊名称！

-- 步骤 1: 确保企业微信 (WeCom) 已打开并切换到前台
tell application targetAppName
    activate 
    delay 1 -- 给予应用启动或切换前台的时间
end tell

-- 步骤 2: 使用 System Events 模拟 UI 交互
try
tell application "System Events"

    -- 检查 WeCom 进程是否在运行
    if exists process targetAppName then
        log "找到进程: " & targetAppName

        tell process targetAppName
            -- 确保窗口已打开
            if exists window 1 then
                log "找到主窗口"

                -- 尝试在聊天列表中查找目标聊天
                try
                    set chatList to {}
                    -- 尝试适配不同的 UI 结构
                    -- 路径 1: Splitter Group 下的 Scroll Area (常见)
                    if exists (scroll area 1 of splitter group 1 of window 1) then
                        set chatList to UI elements of scroll area 1 of splitter group 1 of window 1
                    -- 路径 2: Group 下的 Scroll Area (部分版本)
                    else if exists (scroll area 1 of group 1 of window 1) then
                        set chatList to UI elements of scroll area 1 of group 1 of window 1
                    else
                        -- 调试：如果找不到常见结构，列出窗口下的所有元素类名
                        set windowElements to UI elements of window 1
                        set structureLog to ""
                        repeat with ele in windowElements
                            set structureLog to structureLog & (get class of ele as string) & ", "
                        end repeat
                        error "无法找到聊天列表容器。当前窗口包含: " & structureLog
                    end if

                    log "获取到聊天列表元素数量: " & (count of chatList)

                    set scannedLog to ""
                    set foundChat to false
                    repeat with chatItem in chatList
                        -- 获取名称和描述以便调试打印
                        set itemName to ""
                        set itemDesc to ""
                        try
                            set itemName to name of chatItem
                            set itemDesc to description of chatItem
                        end try
                        
                        log "扫描到聊天窗口 - 名称: [" & itemName & "] 描述: [" & itemDesc & "]"
                        set scannedLog to scannedLog & "• [" & itemName & "] " & itemDesc & return

                        -- 检查 UI 元素的描述是否包含目标群组名称
                        -- 注意: 如果无法识别，可能需要使用 Accessibility Inspector 调整路径
                        -- 增加检查 'name' 属性，提高兼容性
                        if (itemDesc contains targetGroupName) or (itemName contains targetGroupName) then
                            log "找到目标: " & targetGroupName
                            click chatItem
                            set foundChat to true
                            exit repeat
                        end if
                    end repeat

                    if foundChat then
                        -- 通知显示点击成功
                        display notification "成功点击聊天：" & targetGroupName with title "企业微信自动化"
                    else
                        log "未找到目标: " & targetGroupName
                        tell me to display dialog "未找到聊天窗口: " & targetGroupName & "

已扫描到的列表项:
" & scannedLog & "

请确认：
1. 该聊天在左侧列表中可见（未被折叠）。
2. 脚本中的名称与列表显示完全一致。" buttons {"确定"} default button 1 with icon 1
                    end if

                on error errMsg
                    log "发生错误: " & errMsg
                    tell me to display dialog "脚本运行出错: " & errMsg buttons {"确定"} default button 1 with icon 0
                end try
            else
                tell me to display dialog "未找到企业微信的主窗口。请确保企业微信已登录且窗口可见。" buttons {"确定"} default button 1 with icon 0
            end if
        end tell
    end if
end tell
on error errMsg number errNum
    if errNum is -25211 then
        log "【权限错误】脚本没有辅助功能权限 (-25211)。"
        log "请前往 [系统设置] -> [隐私与安全性] -> [辅助功能]，"
        log "确保您的终端应用 (Terminal/iTerm/VSCode) 已被勾选。"
    else
        error errMsg number errNum
    end if
end try
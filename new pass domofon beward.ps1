
# Получаем текущую дату
$currentDate = Get-Date -Format "dd-MM-yyyy"
# Папка куда класть все лог файлы
$logFile = "C:\Users\g.legutin\Desktop\BackUp\1 LogFile to skripts\newPassword.txt"
# Путь к Excel
$excelPath = "C:\Users\g.legutin\Desktop\BackUp\devices.xlsx"
# Читаем устройства из Excel
$devices = Import-Excel -Path $excelPath
# Создаем массив для результата

$targetUser = "user3"
$newPassword = "Qwerty159"



foreach ($device in $devices) {

    #Импортируем данные из таблицы
    $ip = $device.IP 
    $ports = $device.ports
    $Type = $device.Type
    $complex = $device.Complex
    #обрабатываем логин и пароль 
    $user_ = $device.User
    $pass_ = $device.Pass
    $secpasswd_ = ConvertTo-SecureString $pass_ -AsPlainText -Force
    $cred_ = New-Object System.Management.Automation.PSCredential($user_, $secpasswd_)

    #Обрабатываем и ловим ошибки если они есть. 
    try {
        #Отправляем запрос на проверку доступности домфона, а так же чтобы получить модель домофона
        $IP1 = $ip + ":" + $ports
        $URLSet = "http://$IP1/cgi-bin/systeminfo_cgi?action=get"
        $Response = Invoke-WebRequest -Uri $URLSet  -Credential $cred_ 
        #Вылавливаем StatusCode
        $StatusCode = $Response.StatusCode
        #Вылавливаем StatusDescription
        $StatusDescription = $Response.StatusDescription
        #Пишем о доступности домофона в лог
        Add-Content -Path $logFile -Value "[$(Get-Date)] [$complex][$model] Адрес: $IP1 Статус код: $StatusCode, Описание статуса: $StatusDescription "
    }
    catch {
        #Ловим ошибку
        $StatusCode = $_.Exception.Response.StatusCode.value__
        $StatusDescription = $_.Exception.Response.StatusDescription.value__
        #Пишем о недоступности домофона в лог
        Add-Content -Path $logFile -Value "[$(Get-Date)] [$complex][$model] Ошибка при подключении к $IP1, $StatusCode"
    }

    if ($StatusCode -eq 200) {
        #Меняем пароль
        try {
            Invoke-RestMethod -Uri "http://$IP1/cgi-bin/pwdgrp_cgi?action=update&username=$targetUser&password=$newPassword" -Credential $cred_ 
            Add-Content -Path $logFile -Value "[$(Get-Date)] [$complex][$model] Пароль пользователя $targetUser заменили на $IP1"
        }
        catch {
            Add-Content -Path $logFile -Value "[$(Get-Date)] [$complex][$model] Ошибка при подключении к $IP1, пароль не заменили у $targetUser : $_"
        }
    }
}

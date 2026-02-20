#!/usr/bin/env bash
set -euo pipefail

PROJECT="${1:-esp32s3_ap_usb_http}"
BASE="${2:-$HOME/esp/$PROJECT}"

mkdir -p "$BASE/main"
cd "$BASE"

cat > CMakeLists.txt <<'EOCM'
cmake_minimum_required(VERSION 3.16)
include($ENV{IDF_PATH}/tools/cmake/project.cmake)
project(esp32s3_ap_usb_http)
EOCM

cat > sdkconfig.defaults <<'EOSDK'
CONFIG_IDF_TARGET="esp32s3"
CONFIG_ESP_WIFI_SOFTAP_SUPPORT=y
CONFIG_ESP_NETIF_TCPIP_LWIP=y

CONFIG_ESP_CONSOLE_USB_SERIAL_JTAG=y
CONFIG_ESP_CONSOLE_UART_NONE=y

CONFIG_LOG_DEFAULT_LEVEL_INFO=y
EOSDK

cat > main/CMakeLists.txt <<'EOMC'
idf_component_register(
    SRCS "main.c"
    INCLUDE_DIRS "."
    REQUIRES esp_wifi esp_event nvs_flash esp_netif esp_http_server
)
EOMC

cat > main/main.c <<'EOMAIN'
#include <stdio.h>
#include <string.h>
#include "esp_wifi.h"
#include "esp_event.h"
#include "esp_log.h"
#include "nvs_flash.h"
#include "esp_netif.h"
#include "freertos/FreeRTOS.h"
#include "freertos/task.h"
#include "esp_http_server.h"

#define WIFI_SSID "SIM"
#define WIFI_PASS "Lolunia1."
static const char *TAG = "ESP32_AP_HTTP";

int counter = 0;

esp_err_t root_get_handler(httpd_req_t *req)
{
    char resp[512];
    snprintf(resp, sizeof(resp),
        "<!DOCTYPE html><html><head>"
        "<meta http-equiv='refresh' content='2'>"
        "<title>ESP32 Panel</title></head>"
        "<body><h1>ESP32-S3 AP</h1>"
        "<p>SSID: %s</p>"
        "<p>Counter: %d</p>"
        "</body></html>",
        WIFI_SSID, counter);

    httpd_resp_send(req, resp, HTTPD_RESP_USE_STRLEN);
    return ESP_OK;
}

void start_webserver(void)
{
    httpd_config_t config = HTTPD_DEFAULT_CONFIG();
    httpd_handle_t server = NULL;

    if (httpd_start(&server, &config) == ESP_OK) {
        httpd_uri_t uri = {
            .uri = "/",
            .method = HTTP_GET,
            .handler = root_get_handler,
            .user_ctx = NULL
        };
        httpd_register_uri_handler(server, &uri);
    }
}

void wifi_init_softap(void)
{
    ESP_ERROR_CHECK(esp_netif_init());
    ESP_ERROR_CHECK(esp_event_loop_create_default());
    esp_netif_create_default_wifi_ap();

    wifi_init_config_t cfg = WIFI_INIT_CONFIG_DEFAULT();
    ESP_ERROR_CHECK(esp_wifi_init(&cfg));

    wifi_config_t wifi_config = {
        .ap = {
            .ssid = WIFI_SSID,
            .ssid_len = strlen(WIFI_SSID),
            .channel = 1,
            .password = WIFI_PASS,
            .max_connection = 4,
            .authmode = WIFI_AUTH_WPA2_PSK,
        },
    };

    ESP_ERROR_CHECK(esp_wifi_set_mode(WIFI_MODE_AP));
    ESP_ERROR_CHECK(esp_wifi_set_config(WIFI_IF_AP, &wifi_config));
    ESP_ERROR_CHECK(esp_wifi_start());

    ESP_LOGI(TAG, "WiFi AP started. SSID:%s", WIFI_SSID);
}

void app_main(void)
{
    ESP_ERROR_CHECK(nvs_flash_init());
    wifi_init_softap();
    start_webserver();

    while (1) {
        printf("{\"heartbeat\":%d}\n", counter);
        fflush(stdout);
        counter++;
        vTaskDelay(pdMS_TO_TICKS(1000));
    }
}
EOMAIN

PARENT_DIR="$(cd "$BASE/.." && pwd)"
cd "$PARENT_DIR"
zip -r "${PROJECT}.zip" "$PROJECT" >/dev/null

echo "ZIP wygenerowany: ${PARENT_DIR}/${PROJECT}.zip"

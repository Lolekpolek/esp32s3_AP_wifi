#include <stdio.h>
#include <string.h>

#include "esp_err.h"
#include "esp_event.h"
#include "esp_log.h"
#include "esp_netif.h"
#include "esp_system.h"
#include "esp_wifi.h"
#include "freertos/FreeRTOS.h"
#include "freertos/task.h"
#include "nvs_flash.h"
#include "tusb_cdc_acm.h"
#include "tinyusb.h"

#define WIFI_AP_SSID "ESP32S3-LOCAL-AP"
#define WIFI_AP_PASS "esp32s3pass"
#define WIFI_AP_CHANNEL 6
#define WIFI_MAX_STA_CONN 4

static const char *TAG = "ap_usb_json";

static void wifi_init_softap(void)
{
    wifi_init_config_t cfg = WIFI_INIT_CONFIG_DEFAULT();
    ESP_ERROR_CHECK(esp_wifi_init(&cfg));

    ESP_ERROR_CHECK(esp_wifi_set_mode(WIFI_MODE_AP));

    wifi_config_t wifi_config = {
        .ap = {
            .ssid = WIFI_AP_SSID,
            .ssid_len = strlen(WIFI_AP_SSID),
            .channel = WIFI_AP_CHANNEL,
            .password = WIFI_AP_PASS,
            .max_connection = WIFI_MAX_STA_CONN,
            .authmode = WIFI_AUTH_WPA2_PSK,
            .pmf_cfg = {
                .required = false,
            },
        },
    };

    if (strlen(WIFI_AP_PASS) == 0) {
        wifi_config.ap.authmode = WIFI_AUTH_OPEN;
    }

    ESP_ERROR_CHECK(esp_wifi_set_config(WIFI_IF_AP, &wifi_config));
    ESP_ERROR_CHECK(esp_wifi_start());

    ESP_LOGI(TAG, "Wi-Fi AP started: SSID=%s PASSWORD=%s CHANNEL=%d",
             WIFI_AP_SSID,
             strlen(WIFI_AP_PASS) ? WIFI_AP_PASS : "<open>",
             WIFI_AP_CHANNEL);
}

static void usb_cdc_init(void)
{
    tinyusb_config_t tusb_cfg = {
        .device_descriptor = NULL,
        .string_descriptor = NULL,
        .external_phy = false,
    };
    ESP_ERROR_CHECK(tinyusb_driver_install(&tusb_cfg));

    tinyusb_config_cdcacm_t acm_cfg = {
        .usb_dev = TINYUSB_USBDEV_0,
        .cdc_port = TINYUSB_CDC_ACM_0,
        .rx_unread_buf_sz = 64,
        .callback_rx = NULL,
        .callback_rx_wanted_char = NULL,
        .callback_line_state_changed = NULL,
        .callback_line_coding_changed = NULL,
    };

    ESP_ERROR_CHECK(tusb_cdc_acm_init(&acm_cfg));
    ESP_LOGI(TAG, "USB CDC initialized");
}

static void json_sender_task(void *arg)
{
    int temp = 25;
    int hum = 60;
    char json[64];

    while (1) {
        int len = snprintf(json, sizeof(json), "{\"temp\":%d,\"hum\":%d}\r\n", temp, hum);

        esp_err_t err = tinyusb_cdcacm_write_queue(TINYUSB_CDC_ACM_0, (uint8_t *)json, len);
        if (err == ESP_OK) {
            (void)tinyusb_cdcacm_write_flush(TINYUSB_CDC_ACM_0, 0);
        }

        ESP_LOGI(TAG, "USB JSON -> %s", json);

        temp = (temp >= 35) ? 25 : temp + 1;
        hum = (hum >= 80) ? 60 : hum + 2;

        vTaskDelay(pdMS_TO_TICKS(1000));
    }
}

void app_main(void)
{
    esp_err_t ret = nvs_flash_init();
    if (ret == ESP_ERR_NVS_NO_FREE_PAGES || ret == ESP_ERR_NVS_NEW_VERSION_FOUND) {
        ESP_ERROR_CHECK(nvs_flash_erase());
        ret = nvs_flash_init();
    }
    ESP_ERROR_CHECK(ret);

    ESP_ERROR_CHECK(esp_netif_init());
    ESP_ERROR_CHECK(esp_event_loop_create_default());
    esp_netif_create_default_wifi_ap();

    wifi_init_softap();
    usb_cdc_init();

    xTaskCreate(json_sender_task, "json_sender_task", 4096, NULL, 5, NULL);
}

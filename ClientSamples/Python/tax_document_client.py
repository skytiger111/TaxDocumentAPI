"""
稅務文檔 API Python 客戶端範例
"""
import requests
import os
from typing import Optional, Tuple

class TaxDocumentApiClient:
    """稅務文檔 API 客戶端"""
    
    def __init__(self, base_url: str):
        """
        初始化客戶端
        
        Args:
            base_url: API 基礎 URL，例如 'http://localhost:5045'
        """
        self.base_url = base_url.rstrip('/')
        self.session = requests.Session()
    
    def health_check(self) -> bool:
        """
        健康檢查
        
        Returns:
            True 如果服務正常，否則 False
        """
        try:
            url = f"{self.base_url}/api/taxdocument/health"
            response = self.session.get(url, timeout=5)
            return response.status_code == 200
        except:
            return False
    
    def download_document(self, year: str, tax_id: str, output_path: str) -> Tuple[bool, str]:
        """
        下載稅務文檔
        
        Args:
            year: 年度（例如：'2024'）
            tax_id: 統編（11位數字）
            output_path: 輸出檔案路徑
            
        Returns:
            (成功與否, 訊息)
        """
        try:
            url = f"{self.base_url}/api/taxdocument/{year}/{tax_id}"
            print(f"正在請求：{url}")
            
            response = self.session.get(url, timeout=30)
            
            if response.status_code == 200:
                # 成功：儲存檔案
                os.makedirs(os.path.dirname(output_path) or '.', exist_ok=True)
                with open(output_path, 'wb') as f:
                    f.write(response.content)
                
                file_size = len(response.content)
                print(f"✅ 成功下載文檔到：{output_path}")
                print(f"   檔案大小：{file_size} bytes")
                return True, f"文檔下載成功，大小：{file_size} bytes"
            else:
                # 失敗：解析錯誤
                try:
                    error_data = response.json()
                    message = error_data.get('message', '未知錯誤')
                    error_code = error_data.get('errorCode', 'UNKNOWN')
                    print(f"❌ 請求失敗 (HTTP {response.status_code})")
                    print(f"   錯誤訊息：{message}")
                    print(f"   錯誤代碼：{error_code}")
                    return False, message
                except:
                    print(f"❌ 請求失敗 (HTTP {response.status_code})")
                    return False, f"HTTP {response.status_code}"
                    
        except Exception as e:
            print(f"❌ 發生異常：{str(e)}")
            return False, str(e)


def main():
    """主程式"""
    print("=" * 50)
    print("稅務文檔 API Python 客戶端範例")
    print("=" * 50)
    print()
    
    # 建立客戶端（請修改為實際的 API 位址）
    client = TaxDocumentApiClient("http://localhost:5045")
    
    # 1. 健康檢查
    print(">>> 測試 1: 健康檢查")
    is_healthy = client.health_check()
    if is_healthy:
        print("✅ API 服務正常\n")
    else:
        print("❌ API 服務異常")
        print("請檢查服務是否啟動\n")
        return
    
    # 2. 成功案例
    print(">>> 測試 2: 下載文檔（白名單內，檔案存在）")
    client.download_document("2024", "12345678901", "downloads/12345678901_2024.pdf")
    print()
    
    # 3. 白名單拒絕
    print(">>> 測試 3: 白名單拒絕測試")
    client.download_document("2024", "99999999999", "downloads/99999999999_2024.pdf")
    print()
    
    # 4. 檔案不存在
    print(">>> 測試 4: 檔案不存在測試")
    client.download_document("2023", "12345678901", "downloads/12345678901_2023.pdf")
    print()
    
    # 5. 參數錯誤
    print(">>> 測試 5: 參數格式錯誤測試（統編只有8位）")
    client.download_document("2024", "12345678", "downloads/invalid.pdf")
    print()
    
    print("=" * 50)
    print("測試完成！")
    print("=" * 50)


if __name__ == "__main__":
    main()

package com.ksyusha.buckme;
import android.security.keystore.*;
import android.util.Base64;
import java.security.KeyStore;
import javax.crypto.*;
import javax.crypto.spec.GCMParameterSpec;
import java.util.Arrays;
final class Vault {
 static SecretKey key(boolean create)throws Exception {
  String alias="BuckMe.ledger.v1";
  KeyStore ks=KeyStore.getInstance("AndroidKeyStore");ks.load(null);
  if(ks.containsAlias(alias))return (SecretKey)ks.getKey(alias,null);
  if(!create)throw new java.io.IOException("Missing ledger key");
  KeyGenerator gen=KeyGenerator.getInstance("AES","AndroidKeyStore");
  gen.init(new KeyGenParameterSpec.Builder(alias,KeyProperties.PURPOSE_ENCRYPT|KeyProperties.PURPOSE_DECRYPT).setKeySize(256).setBlockModes(KeyProperties.BLOCK_MODE_GCM).setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE).build());
  return gen.generateKey();
 }
 static String seal(String value)throws Exception {
  Cipher c=Cipher.getInstance("AES/GCM/NoPadding");c.init(Cipher.ENCRYPT_MODE,key(true));
  byte[] iv=c.getIV();if(iv.length!=12)throw new java.io.IOException();
  byte[] encrypted=c.doFinal(value.getBytes("UTF-8"));byte[] data=Arrays.copyOf(iv,iv.length+encrypted.length);
  System.arraycopy(encrypted,0,data,iv.length,encrypted.length);
  return Base64.encodeToString(data,Base64.NO_WRAP);
 }
 static String open(String data)throws Exception {
  byte[] b=Base64.decode(data,Base64.NO_WRAP);
  Cipher c=Cipher.getInstance("AES/GCM/NoPadding");c.init(Cipher.DECRYPT_MODE,key(false),new GCMParameterSpec(128,b,0,12));
  return new String(c.doFinal(b,12,b.length-12),"UTF-8");
 }
}

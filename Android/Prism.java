package com.ksyusha.buckme;

import android.content.Context;
import android.graphics.Bitmap;
import android.opengl.*;
import android.view.MotionEvent;
import java.nio.*;
import javax.microedition.khronos.egl.EGLConfig;
import javax.microedition.khronos.opengles.GL10;
import static android.opengl.GLES20.*;

final class Prism extends GLSurfaceView implements GLSurfaceView.Renderer {
 private final Bitmap image;
 private final float shine;
 private final FloatBuffer verts=ByteBuffer.allocateDirect(36*6*4).order(ByteOrder.nativeOrder()).asFloatBuffer();
 private final float[] projection=new float[16],view=new float[16],mvp=new float[16];
 private int program;
 private volatile float yaw=-18,pitch=9;
 private float x,y;
 Prism(Context c,Bitmap image,float shine){
  super(c);this.image=image;this.shine=shine;
  float w=1.62f,h=1,z=.026f;
  float[][] points={{-w,-h,z},{w,-h,z},{w,h,z},{-w,h,z},{-w,-h,-z},{w,-h,-z},{w,h,-z},{-w,h,-z}};
  int[][] sides={{0,1,2,3},{5,4,7,6},{4,0,3,7},{1,5,6,2},{3,2,6,7},{4,5,1,0}};
  for(int f=0;f<6;f++)for(int k:new int[]{0,1,2,0,2,3}){
   verts.put(points[sides[f][k]]);verts.put(k==1||k==2?1f:0f);verts.put(k<2?1f:0f);verts.put(f<2?0f:1f);
  }
  setEGLContextClientVersion(2);setRenderer(this);setRenderMode(RENDERMODE_WHEN_DIRTY);
 }
 private int shader(int type,String s){
  int id=glCreateShader(type);glShaderSource(id,s);glCompileShader(id);return id;
 }
 public void onSurfaceCreated(GL10 unused,EGLConfig config){
  glEnable(GL_DEPTH_TEST);glClearColor(.04f,.02f,.08f,1);
  program=glCreateProgram();
  glAttachShader(program,shader(GL_VERTEX_SHADER,"uniform mat4 m;attribute vec3 pos;attribute vec3 info;varying vec3 v;void main(){v=info;gl_Position=m*vec4(pos,1.0);}"));
  glAttachShader(program,shader(GL_FRAGMENT_SHADER,"precision mediump float;varying vec3 v;uniform sampler2D tex;uniform float shine;uniform float phase;void main(){float t=v.x+.43*v.y+phase;vec3 hue=.5+.5*cos(vec3(0.,2.09,4.19)+11.*t);vec3 base=texture2D(tex,v.xy).rgb;float band=pow(max(0.,cos(5.8*t)),12.);vec3 foil=base+shine*hue*band*.65;gl_FragColor=vec4(mix(foil,vec3(.72,.67,.84),v.z),1.);}"));
  glLinkProgram(program);glUseProgram(program);
  int[] tex=new int[1];glGenTextures(1,tex,0);glBindTexture(GL_TEXTURE_2D,tex[0]);
  glTexParameteri(GL_TEXTURE_2D,GL_TEXTURE_MIN_FILTER,GL_LINEAR);glTexParameteri(GL_TEXTURE_2D,GL_TEXTURE_MAG_FILTER,GL_LINEAR);
  glTexParameteri(GL_TEXTURE_2D,GL_TEXTURE_WRAP_S,GL_CLAMP_TO_EDGE);glTexParameteri(GL_TEXTURE_2D,GL_TEXTURE_WRAP_T,GL_CLAMP_TO_EDGE);
  GLUtils.texImage2D(GL_TEXTURE_2D,0,image,0);
 }
 public void onSurfaceChanged(GL10 unused,int w,int h){
  glViewport(0,0,w,h);float ratio=(float)w/Math.max(1,h);
  float top=.44f/Math.min(1,ratio);android.opengl.Matrix.frustumM(projection,0,-top*ratio,top*ratio,-top,top,1,20);
 }
 public void onDrawFrame(GL10 unused){
  glClear(GL_COLOR_BUFFER_BIT|GL_DEPTH_BUFFER_BIT);
  android.opengl.Matrix.setIdentityM(view,0);android.opengl.Matrix.translateM(view,0,0,0,-5);
  android.opengl.Matrix.rotateM(view,0,pitch,1,0,0);android.opengl.Matrix.rotateM(view,0,yaw,0,1,0);
  android.opengl.Matrix.multiplyMM(mvp,0,projection,0,view,0);
  glUniformMatrix4fv(glGetUniformLocation(program,"m"),1,false,mvp,0);
  glUniform1f(glGetUniformLocation(program,"shine"),shine);glUniform1f(glGetUniformLocation(program,"phase"),(yaw+pitch)/90f);
  for(int i=0;i<2;i++){int a=glGetAttribLocation(program,i==0?"pos":"info");verts.position(i*3);glEnableVertexAttribArray(a);glVertexAttribPointer(a,3,GL_FLOAT,false,24,verts);}
  glDrawArrays(GL_TRIANGLES,0,36);
 }
 public boolean onTouchEvent(MotionEvent e){
  if(e.getActionMasked()==MotionEvent.ACTION_MOVE){yaw+=(e.getX()-x)*240/Math.max(1,getWidth());pitch-=(e.getY()-y)*180/Math.max(1,getHeight());requestRender();}
  x=e.getX();y=e.getY();return true;
 }
}

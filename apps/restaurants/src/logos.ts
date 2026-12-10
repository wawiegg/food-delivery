import {BadRequestException,Body,ConflictException,Controller,ForbiddenException,Get,Header,NotFoundException,Param,Post,Req,StreamableFile,UseGuards} from '@nestjs/common';
import {randomUUID} from 'node:crypto';
import {Database} from './database.js';
import {IdentityGuard} from './access.js';
import type {AuthRequest} from './access.js';
import {MenuStorage,normalizeLogo} from './menu-storage.js';

export async function validateLogo(db:Pick<Database,'restaurantLogo'>,id:string,actor:string,restaurantId?:string){
  const logo=await db.restaurantLogo.findUnique({where:{id},include:{restaurant:{select:{id:true}}}});
  const sameRestaurant=restaurantId!==undefined && logo?.restaurant?.id===restaurantId;
  if(!logo || (logo.ownerId!==actor && !sameRestaurant))throw new BadRequestException('Choose a logo uploaded for your restaurant');
  if(logo.restaurant && logo.restaurant.id!==restaurantId)throw new ConflictException('This logo already belongs to another restaurant');
}
export function profileView<T extends {logoId:string|null}>(row:T){return {...row,logoUrl:row.logoId?`/restaurant-onboarding/logos/${row.logoId}`:null};}

@Controller()
export class LogoController {
  constructor(private readonly db:Database,private readonly storage:MenuStorage){}

  @Post('restaurant-onboarding/logos') @UseGuards(IdentityGuard)
  async upload(@Req()request:AuthRequest,@Body()input:unknown){
    if(!['CUSTOMER','RESTAURANT'].includes(request.actor.role))throw new ForbiddenException();
    const data=await normalizeLogo(input),id=randomUUID(),key=`restaurant-logos/${request.actor.id}/${id}.png`;
    await this.storage.put(key,data,'image/png');
    try{await this.db.restaurantLogo.create({data:{id,ownerId:request.actor.id,objectKey:key,bytes:data.length}});}catch(error){await this.storage.remove(key).catch(()=>undefined);throw error;}
    return {id,logoUrl:`/restaurant-onboarding/logos/${id}`};
  }

  @Get('restaurant-onboarding/logos/:logoId') @UseGuards(IdentityGuard) @Header('X-Content-Type-Options','nosniff')
  async privateLogo(@Param('logoId')logoId:string,@Req()request:AuthRequest){
    const logo=await this.db.restaurantLogo.findUnique({where:{id:logoId},include:{restaurant:{select:{id:true}}}});
    if(!logo)throw new NotFoundException();
    const allowed=logo.ownerId===request.actor.id || (logo.restaurant && (request.actor.role==='ADMIN' || await this.db.restaurantMember.findUnique({where:{restaurantId_userId:{restaurantId:logo.restaurant.id,userId:request.actor.id}}})));
    if(!allowed)throw new NotFoundException();
    return new StreamableFile(await this.storage.get(logo.objectKey),{type:'image/png'});
  }

  @Get('catalog/restaurants/:id/logo/:logoId') @Header('X-Content-Type-Options','nosniff')
  async publicLogo(@Param('id')id:string,@Param('logoId')logoId:string){
    const restaurant=await this.db.restaurant.findFirst({where:{id,logoId,status:'APPROVED',active:true},include:{logo:true}});
    if(!restaurant?.logo)throw new NotFoundException();
    return new StreamableFile(await this.storage.get(restaurant.logo.objectKey),{type:'image/png'});
  }
}
